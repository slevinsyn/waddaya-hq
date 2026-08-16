# ADR-005 — PostgreSQL Row-Level Security (RLS) for Multi-Tenancy

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-001 (INL — tenant_id claim), ADR-003 (PostgreSQL), P3-02 (RLS implementation task)

---

## Context — Tenant Isolation Is a Business Requirement, Not a Technical Preference

Wone-ITSM is a multi-tenant product. Multiple customers share the same application instance. Each customer's data — tickets, users, SLA policies, KB articles, audit logs — must be invisible to every other customer. A data leak between tenants is a product-ending event.

The multi-tenancy strategy must satisfy:

1. **Security:** Tenant A cannot see, modify, or infer the existence of Tenant B's data under any circumstance — including bugs in application code
2. **Cost:** Isolation must not require a separate database instance per tenant (this would make the product economically unviable for 50+ tenants on a shared VPS)
3. **Path agnostic:** The isolation mechanism must work identically on BTP-managed PostgreSQL and self-hosted PostgreSQL (per ADR-002 and ADR-003)
4. **Developer ergonomics:** The isolation must not require every developer to manually add `WHERE tenant_id = ?` to every query — this is error-prone and will fail

---

## Options Evaluated

### Option A — SAP `cds-mtxs` (CAP Native Multi-Tenancy)

SAP provides `@sap/cds-mtxs` for multi-tenant CAP applications. It uses HDI containers (schema-per-tenant) with SAP Service Manager for tenant lifecycle management.

**Why rejected:**

- **BTP-only.** `cds-mtxs` is tightly coupled to SAP BTP's Service Manager, SaaS Provisioning Service, and HDI container management. None of these exist on Path 2 (VPS/AWS). Adopting `cds-mtxs` would mean Path 1 has database-level isolation and Path 2 has... nothing, or a completely different approach.
- **Cost at scale.** Each HDI container is a separate database schema with its own connection pool. At 100 tenants, this means 100 schema deployments, 100 migration runs on every update, and connection pool exhaustion risks.
- **Operational overhead.** Schema-per-tenant makes cross-tenant analytics (P3-03), platform-level admin operations, and database maintenance significantly more complex.

### Option B — Application-Level Filtering Only

Add `tenant_id` to every table. Application code adds `WHERE tenant_id = :currentTenant` to every query. No database-level enforcement.

**Why rejected:**

- **Single bug = data leak.** One missed `WHERE` clause, one ORM query without the tenant filter, one raw SQL query in a migration script — and tenant data is exposed. This is the most common multi-tenancy failure mode in SaaS products.
- **Cannot be audited.** There is no way to prove to ARC reviewers or FTR reviewers that tenant isolation holds without inspecting every single database query in the codebase. The attack surface grows with every feature.
- **Developer burden.** Every query, every report, every export, every analytics aggregation must include the tenant filter. This is unreasonable for an associate-level team.

### Option C — PostgreSQL Row-Level Security (Selected)

Add `tenant_id` to every tenant-scoped table. Enforce isolation at the database level using PostgreSQL RLS policies. The database itself refuses to return rows that do not match the current session's tenant context — regardless of what the application query says.

**Why selected:**

- **Defence in depth.** Even if application code has a bug and issues a query without a tenant filter, the database returns only the current tenant's rows. The isolation is enforced below the application layer — it cannot be bypassed by application bugs.
- **Path agnostic.** RLS is a core PostgreSQL feature. It works identically on BTP-managed PostgreSQL, self-hosted PostgreSQL, and Amazon RDS. No BTP dependency.
- **Developer ergonomics.** Once RLS policies are defined and the tenant context is set on each database session (via `SET app.current_tenant = :tenantId`), developers write queries without thinking about tenant isolation. The database handles it.
- **Auditable.** ARC and FTR reviewers can inspect the RLS policies directly — they are SQL, stored in the database, and independently verifiable. A penetration test can confirm isolation by attempting cross-tenant queries.

---

## Decision

Wone-ITSM uses PostgreSQL Row-Level Security (RLS) as the primary tenant isolation mechanism. Every tenant-scoped table has a `tenant_id` column and an RLS policy that restricts row access to the current session's tenant context.

---

## Implementation Design

### Tenant Context Injection

The INL (ADR-001) normalises every authenticated request into an internal token containing `tenant_id`. The CAP middleware extracts `tenant_id` from this token and sets it on the database session before any query executes:

```sql
SET app.current_tenant = '<tenant_id>';
```

This session variable is read by every RLS policy. If the variable is not set, the policy denies all rows — fail-closed, not fail-open.

### RLS Policy Template

Every tenant-scoped table gets this policy:

```sql
ALTER TABLE <table_name> ENABLE ROW LEVEL SECURITY;
ALTER TABLE <table_name> FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON <table_name>
  USING (tenant_id = current_setting('app.current_tenant')::uuid);
```

`FORCE ROW LEVEL SECURITY` ensures that even the table owner is subject to RLS. Without `FORCE`, a superuser or table owner bypasses RLS — this would be a security gap.

### Tables That Get RLS

Every table with a `tenant_id` column. This includes:

- Ticket, TicketComment, TicketHistory
- User, Membership, Role (tenant-scoped roles)
- SLAPolicy, SLAPolicyMatrix, SLATimer, EscalationThreshold
- ServiceCategory, ServiceItem, ServiceRequest, ApprovalStage
- ChangeRecord, CABGate, ImplementationTask, TransportRequest
- KBArticle, KBChunk, EmbeddingVector
- SAPDestination, SAPEvent, SuppressionRule
- ConsentRecord, DataRetentionPolicy, DSARRequest
- BillingPlan, UsageEvent, Invoice
- AuditEntry (tenant-scoped audit entries)
- TenantConfig, Department, Project
- Workflow, WorkflowState, WorkflowTransition, WorkflowGuard, WorkflowAction

### Tables That Do NOT Get RLS

- **Tenant** — the tenant registry itself is platform-level, not tenant-scoped
- **IdentityProvider** — IdP configurations are managed by WaddayaPlatformAdmin
- **Platform-level configuration tables** — feature flags, system health, platform audit log

### Application DB User

The CAP application connects to PostgreSQL with a restricted database user that:

- Has `SELECT`, `INSERT`, `UPDATE`, `DELETE` on application tables
- Does NOT have `SUPERUSER`, `BYPASSRLS`, or table ownership
- Is subject to all RLS policies

A separate migration user (used only during schema deployments) has elevated privileges but is never used at runtime.

---

## Rollout Strategy

RLS is **not enabled on day one.** It is the highest-risk task on the board (P3-02, Phase 3, 8 weeks effort).

**Phase 1:** All tables include `tenant_id` column from the start. Application-level filtering (`WHERE tenant_id = ?`) is used. This is not secure multi-tenancy — it is a development convenience that prepares the schema for RLS.

**Phase 3 (P3-02):** RLS is enabled incrementally — one table at a time, behind feature flags:
1. Enable RLS on `Ticket` table → run full regression → verify no cross-tenant leakage
2. Enable on `User` and `Membership` → regression
3. Enable on SLA tables → regression
4. Continue until all tenant-scoped tables are covered
5. Remove application-level tenant filters (now redundant)

This incremental approach prevents a "big bang" migration that could break the entire application.

---

## Constraints and Known Limitations

**RLS adds marginal query overhead.**
Each query incurs a policy evaluation. In benchmarks, this is typically <1ms per query. At Wone-ITSM's expected query volume (not a high-frequency trading system), this is negligible.

**Connection pooling must be tenant-context-aware.**
PgBouncer in transaction mode resets session variables between transactions. The application must set `app.current_tenant` at the start of every transaction, not once per connection. This is handled in the CAP middleware.

**Schema migrations require elevated privileges.**
The application DB user cannot create or modify RLS policies. Schema migrations (adding new tables, modifying policies) require a separate migration user. The CI/CD pipeline must use the migration user for deployments and the application user for runtime.

**RLS does not protect against SQL injection that sets the session variable.**
If an attacker can execute arbitrary SQL (via SQL injection), they could potentially `SET app.current_tenant` to another tenant's ID. This is mitigated by: (a) CAP's OData layer prevents raw SQL injection by design, (b) parameterised queries everywhere, (c) the application DB user does not have permission to execute `SET` on arbitrary session variables — only the middleware wrapper sets it via a trusted code path.

---

## Consequences

**Positive:**

- Tenant isolation enforced at the database level — application bugs cannot leak data
- Path agnostic — works identically on BTP PostgreSQL, self-hosted, and RDS
- Auditable — RLS policies are inspectable SQL, verifiable by ARC/FTR reviewers and penetration testers
- Developer ergonomics — developers write standard queries, database handles isolation
- Incremental rollout reduces risk — no big-bang migration

**Negative / Trade-offs:**

- RLS is deferred to Phase 3 — Phase 1 and 2 rely on application-level filtering (less secure, acceptable for pre-production)
- Connection pooling configuration requires care (transaction-mode-aware tenant context setting)
- 8 weeks implementation effort in Phase 3 — the single highest-effort task on the board
- Schema migrations require a separate elevated DB user and careful CI/CD pipeline design

---

## Next Steps

- P1-03 (CAP CDS Data Model) must include `tenant_id` column on all tenant-scoped tables from day one
- P1-02 (INL) must include `tenant_id` in the normalised internal token claims
- P3-02 (Multi-Tenant Architecture) implements RLS incrementally per the rollout strategy above
- Phase 5 (UAT) must include a tenant isolation penetration test — attempt cross-tenant data access via API
