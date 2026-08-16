# ADR-003 — PostgreSQL as Primary Database

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-005 (PostgreSQL RLS for Multi-Tenancy), ADR-006 (Encryption-at-Rest Strategy)

---

## Context — Why This Decision Matters

SAP CAP supports multiple database backends: SAP HANA Cloud, PostgreSQL (via `@cap-js/postgres`), and SQLite (for development only). The database choice for Wone-ITSM is not a simple preference — it has direct consequences for cost, deployment flexibility, multi-tenancy strategy, AI capabilities, and certification.

The decision must satisfy three constraints simultaneously:

1. **Path 1 (BTP):** Must be deployable as a BTP hyperscaler option — SAP offers PostgreSQL on BTP as a hyperscaler-backed service
2. **Path 2 (VPS/AWS):** Must be self-hostable on a $10–20/month VPS without licensing fees
3. **AI pipeline:** Must support vector similarity search for the Knowledge Management embedding pipeline (P1-16) and future AI features (P2-03, P4-01, P4-03)

---

## Options Evaluated

### Option A — SAP HANA Cloud

The SAP-native choice. Full integration with CAP, native multi-tenancy via HDI containers, and first-class BTP support.

**Why rejected:**

- **Cost is prohibitive.** HANA Cloud starts at approximately €500–600/month for the smallest instance. For a startup building an MVP targeting cost-sensitive markets (India and Kenya), this eliminates Path 2 entirely and strains Path 1 economics.
- **Path 2 incompatible.** HANA Cloud cannot be self-hosted. There is no open-source HANA equivalent. Path 2 customers would need a completely different database, splitting the data layer.
- **No vector search.** HANA Cloud does not natively support pgvector-equivalent similarity search. The AI pipeline (P1-16, P2-03, P4-03) would require a separate vector database (Pinecone, Weaviate, Qdrant) — adding cost, complexity, and another service to maintain.
- **HDI container multi-tenancy is over-engineered for this product.** HDI containers provide schema-level isolation per tenant via SAP's service manager. This is powerful but tightly coupled to BTP's provisioning model and incompatible with Path 2 self-hosted deployments. PostgreSQL RLS (ADR-005) achieves tenant isolation at the row level without BTP dependency.

### Option B — PostgreSQL via `@cap-js/postgres` (Selected)

Use PostgreSQL as the single database for both paths. On BTP (Path 1), provision via the PostgreSQL hyperscaler option. On VPS/AWS (Path 2), self-host or use managed PostgreSQL (RDS, Hetzner managed DB).

**Why selected:**

- **Zero licensing cost.** PostgreSQL is open-source. Self-hosted cost is $0 beyond compute.
- **Both paths supported.** BTP offers PostgreSQL as a hyperscaler service (managed by AWS/Azure/GCP behind BTP). Path 2 self-hosts or uses RDS. Same engine, same SQL dialect, same CAP adapter.
- **pgvector extension.** PostgreSQL's pgvector extension enables vector similarity search natively — no separate vector database needed. The KB embedding pipeline (P1-16), AI ticket classification (P2-03), and SAP Note suggestions (P4-03) all use pgvector with the same `all-MiniLM-L6-v2` embedding model, stored alongside relational data in the same database.
- **RLS for multi-tenancy.** PostgreSQL Row-Level Security (ADR-005) provides tenant isolation at the database level without BTP dependency. This works identically on BTP-managed PostgreSQL and self-hosted PostgreSQL.
- **CAP support is production-grade.** `@cap-js/postgres` is actively maintained by SAP and supports CDS schema deployment, managed aspects (`cuid`, `managed`), and `@restrict` annotations.
- **Operational maturity.** PostgreSQL has decades of production hardening, extensive tooling (pg_dump, pg_basebackup, pgAdmin, Datagrip), and a massive community. Associate-level developers can find answers to any PostgreSQL question within minutes.

### Option C — MongoDB

NoSQL option. Flexible schema, JSON-native, popular with Node.js developers.

**Why rejected:**

- CAP does not support MongoDB natively. A custom adapter would be required — significant engineering effort with no community support.
- ITIL data is inherently relational (tickets reference users, SLA policies, resolver groups, service catalog items, transport requests). Modelling this in MongoDB requires denormalisation that creates update anomalies.
- No equivalent of RLS for multi-tenancy — application-level tenant filtering only, which is less secure.
- ARC reviewers expect relational data models in SAP ecosystem solutions. A NoSQL backend would require significant justification.

---

## Decision

PostgreSQL is the sole database for Wone-ITSM across both deployment paths, using `@cap-js/postgres` as the CAP adapter and pgvector for AI/vector workloads.

---

## Configuration by Deployment Path

| Aspect | Path 1 (BTP) | Path 2 (VPS) | Path 2 (AWS) |
| --- | --- | --- | --- |
| Provisioning | BTP Hyperscaler PostgreSQL service | Docker container or OS-level install | Amazon RDS for PostgreSQL |
| Version target | 15+ (BTP-managed) | 15+ (self-managed) | 15+ (AWS-managed) |
| pgvector | Enabled via BTP service parameters | Installed as extension (`CREATE EXTENSION vector`) | Enabled in RDS parameter group |
| Backups | BTP-managed automated backups | pg_basebackup + S3 upload (ADR-007) | RDS automated backups + snapshots |
| Encryption at rest | BTP-managed | LUKS full-disk or TDE (ADR-006) | RDS encryption via KMS (ADR-006) |
| Connection pooling | BTP service binding | PgBouncer sidecar container | RDS Proxy or PgBouncer |
| High availability | BTP-managed | Manual failover (acceptable for early stage) | Multi-AZ RDS |

---

## pgvector — Why Not a Separate Vector Database

The AI pipeline requires vector similarity search for three features:

1. **P1-16 — Knowledge Base:** Embed KB articles, search by semantic similarity during incident creation
2. **P2-03 — AI Ticket Classification:** Embed ticket text, find similar resolved tickets for auto-routing
3. **P4-03 — SAP Note Suggestions:** Embed SAP Notes, surface relevant notes during incident triage

A separate vector database (Pinecone, Weaviate, Qdrant) would add cost ($70+/month for Pinecone starter), another service to deploy and monitor, and data synchronisation complexity between the relational store and the vector store.

pgvector stores vectors alongside relational data in the same PostgreSQL instance. A KB article's text content, metadata, and embedding vector live in the same transactional context. No sync jobs, no eventual consistency, no additional infrastructure.

**Scale boundary:** pgvector performs well up to approximately 500,000 vectors with HNSW indexing. If vector count exceeds this threshold (unlikely before Phase 4), the decision should be revisited. Until then, pgvector is the correct choice on cost, simplicity, and operational grounds.

---

## Constraints and Known Limitations

**CAP's PostgreSQL support has minor gaps compared to HANA.**
Some advanced CDS features (e.g., certain temporal data patterns, fuzzy search) work only with HANA. None of these are required for Wone-ITSM's feature set. If a future feature requires HANA-specific CDS capabilities, this ADR should be revisited.

**BTP Hyperscaler PostgreSQL is managed by the underlying cloud provider, not SAP.**
On BTP, PostgreSQL is provisioned via AWS RDS or Azure Database for PostgreSQL behind the scenes. SAP manages the service binding but the database itself is managed by the cloud provider. This means BTP-side PostgreSQL updates follow the cloud provider's maintenance schedule, not SAP's.

**pgvector requires explicit extension enablement.**
pgvector is not enabled by default on any PostgreSQL deployment. Each deployment path must explicitly enable the extension during provisioning. The onboarding CLI (P2-06) must include this step.

---

## Consequences

**Positive:**

- Single database engine across both deployment paths — no data layer divergence
- Zero licensing cost for Path 2 customers
- pgvector eliminates the need for a separate vector database — reduces infrastructure complexity and cost
- RLS-based multi-tenancy works identically on all PostgreSQL deployments (ADR-005)
- Extensive tooling and community support — associate-level developers can be productive immediately
- ARC reviewers see a standard, well-understood data platform

**Negative / Trade-offs:**

- No HDI container isolation (BTP-native pattern) — RLS provides row-level, not schema-level isolation
- Minor CDS feature gaps compared to HANA (not relevant to current feature set)
- pgvector has a practical scale ceiling (~500K vectors) — must be monitored as AI features grow
- Self-hosted PostgreSQL on Path 2 requires the customer or Waddaya to manage backups, updates, and availability (addressed in ADR-007)

---

## Next Steps

- P1-03 (CAP CDS Data Model) builds against `@cap-js/postgres`
- P1-16 (Knowledge Management) enables pgvector and builds the embedding pipeline
- ADR-005 (PostgreSQL RLS) defines the multi-tenancy isolation strategy
- ADR-006 (Encryption-at-Rest) defines encryption requirements per deployment path
- ADR-007 (Disaster Recovery) defines backup and restoration procedures per deployment path
