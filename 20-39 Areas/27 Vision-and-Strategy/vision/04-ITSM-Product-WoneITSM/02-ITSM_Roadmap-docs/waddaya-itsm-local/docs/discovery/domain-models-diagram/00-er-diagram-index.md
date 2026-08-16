---
document: Wone-ITSM ER Diagram Index
version: 3
date: 2026-03-20
source: Data Dictionary v5
total_diagrams: 11
total_entities: 64
---

# Wone-ITSM — ER Diagram Index

This index lists every ER diagram file for the Wone-ITSM platform. Each file is self-contained: it includes a Mermaid `erDiagram` block, a detailed description of every entity and relationship, and cross-journey FK references.

All entities are multi-tenant. Every table carries a `tenant_id` foreign key to `Tenant` unless the entity is global (e.g., Priority lookup). Row-Level Security (RLS) policies filter on `tenant_id` at the PostgreSQL layer. The deployment model supports three paths — P1 (SAP BTP), P2 (Hetzner/DO VPS with Keycloak), and Local (developer sandbox) — and path-sensitive entities carry an explicit `path` ENUM.

---

## Journey Files

| File | Journey | Domain | Entities | Split |
|---|---|---|---|---|
| `J1-er-identity-authentication.md` | J1 | Identity & Authentication | 10 | — |
| `J2a-er-rbac-tenant-lifecycle.md` | J2 | RBAC & Tenant Lifecycle | 9 | 1 of 2 |
| `J2b-er-billing-privacy.md` | J2 | Billing & Data Privacy | 8 | 2 of 2 |
| `J3a-er-incident-operations.md` | J3 | Incident Operations | 9 | 1 of 2 |
| `J3b-er-problem-management.md` | J3 | Problem Management | 2 | 2 of 2 |
| `J4-er-sap-integration.md` | J4 | SAP Integration | 9 | — |
| `J5-er-sla-notification.md` | J5 | SLA & Notification | 9 | — |
| `J6-er-change-management.md` | J6 | Change Management | 7 | — |
| `J7-er-service-catalog-request.md` | J7 | Service Catalog & Request Management | 9 | — |
| `J8-er-knowledge-management-ai.md` | J8 | Knowledge Management & AI | 7 | — |
| `J-cross-er-cmdb.md` | J-Cross | Configuration Management Database | 3 | — |

---

## Split Diagrams

Two journeys required splitting to stay within the 10-entity-per-diagram limit:

**J2 — Platform Core** split into RBAC & Tenant Lifecycle (J2a) and Billing & Data Privacy (J2b). The split follows the bounded-context boundary: access control and tenant operations vs. commercial billing and data retention.

**J3 — Incident & Problem Management** split into Incident Operations (J3a) and Problem Management (J3b). The split follows the ITIL process boundary: day-to-day incident handling vs. root cause analysis and known-error tracking.

Each split pair contains forward/backward references in its YAML front matter (`continuation` / `continues_from`) and in the description text.

---

## Cross-Journey FK Reference Index

Every foreign key that crosses a domain boundary is listed below. These are the integration seams of the platform.

| Source Entity | Source Field | Target Entity | Target Journey | Nature |
|---|---|---|---|---|
| DSARRequest | service_request_id | ServiceRequest | J7 | DSAR fulfilment via service catalog |
| AuthType | credential_ref | SecretReference | J2 | Credential storage abstraction |
| SAPEvent | ticket_id | Ticket | J3 | Auto-created incident from SAP event |
| Ticket | ci_id | SAPSystem / BusinessService | CMDB | Affected configuration item |
| Ticket | sla_timer_id | SLATimer | J5 | SLA tracking |
| ProblemRecord | ci_id | SAPSystem / BusinessService | CMDB | Affected configuration item |
| ChangeRecord | ci_id | SAPSystem / BusinessService | CMDB | Changed configuration item |
| SAPSystem | destination_id | SAPDestination | J4 | RFC/HTTP connectivity |
| SAPSystem | owner | User | J1 | System ownership |
| BusinessService | owning_team | Team | J3 | Service ownership |
| BusinessService | sla_policy_ref | SLAPolicy | J5 | Service-level governance |
| KEDBEntry | linked_problem_id | ProblemRecord | J3 | Known error to problem linkage |
| KEDBEntry | kb_article_id | KBArticle | J8 | KEDB to KB article reference |
| HistoricalTicketEmbedding | ticket_id | Ticket | J3 | Resolved ticket vectorisation |
| HistoricalTicketEmbedding | resolver_group_id | ResolverGroup | J3 | Resolution routing data |
| ServiceItem | sla_policy_ref | SLAPolicy | J5 | Request SLA governance |
| ServiceItem | workflow_id | FulfillmentWorkflow | J7 | Fulfilment automation |
| FulfillmentWorkflow | sla_policy_ref | SLAPolicy | J5 | Workflow SLA |
| TransportRequest | landscape_path_id | SAPLandscapePath | J6 | Transport route definition |
| SLAPolicy | calendar_ref | FactoryCalendar | J5 | Business hours for SLA calculation |

---

## Shared Entities

The following entities appear as lightweight references in multiple journey diagrams. The authoritative definition (with all attributes) lives in the journey listed under "Owner."

| Entity | Owner | Referenced By |
|---|---|---|
| Tenant | J1 | J2a, J2b, J3a, J4, J5, J6, J7, J8, CMDB |
| User | J1 | J2a, J3a, J6, J7, J8 |
| Role | J1 | J2a |
| Ticket | J3a | J4, J5, J8 |
| ResolverGroup | J3a | J8 |
| Team | J3a | CMDB |
| ProblemRecord | J3b | J8 |
| SAPDestination | J4 | CMDB |
| SLAPolicy | J5 | J7, CMDB |
| SecretReference | J2a | J4 |
| ServiceRequest | J7 | J1 (via DSARRequest) |
