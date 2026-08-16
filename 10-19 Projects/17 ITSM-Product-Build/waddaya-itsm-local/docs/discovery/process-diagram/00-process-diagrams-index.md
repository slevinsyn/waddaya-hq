# Wone-ITSM — Process Diagrams Index

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Structure:** One file per journey, each self-contained with diagrams, descriptions, and cross-references.

---

## Conventions (Shared Across All Files)

**Path-Agnostic Service Names (ADR-002):** All diagrams use interface names rather than BTP-specific service names. Each interface has per-path implementations.

| Interface Name | Path 1 Implementation | Path 2 Implementation |
|---|---|---|
| SecretService | BTP Credential Store REST API | Encrypted .env.vault decrypted at startup with master key from OS keyring |
| AuditService | BTP Audit Log Service via @sap/audit-logging (tamper-proof, SAP-managed) | PostgreSQL audit_log table, insert-only DB user, SHA-256 hash chain (tamper-evident) |
| DestinationService | BTP Destination Service + Cloud Connector | Self-managed sap_destinations table, credentials via SecretService |

**Canonical Roles (P1-09):** WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser.

**Mermaid Standard:** Grayscale palette, LR default direction, max 12 nodes per process diagram, subgraphs on 6+ nodes, all text in quotes, stadium shapes for start/end.

---

## Journey Files

| File | Journey | Scope | Diagrams | Task IDs |
|------|---------|-------|----------|----------|
| [process-diagrams-J1-tenant-onboarding.md](process-diagrams-J1-tenant-onboarding.md) | J1 — Tenant Onboarding | Auth architecture, onboarding flow, Keycloak auth sequence | 1, 2, 3 | P1-01, P1-02, P2-06, P2-07 |
| [process-diagrams-J2-platform-administration.md](process-diagrams-J2-platform-administration.md) | J2 — Platform Administration | Access control, combined security, secrets loading, audit logging, security workflow | 4, 5, 6, 7, 8 | P1-09, P1-11, P1-12 |
| [process-diagrams-J3-incident-lifecycle.md](process-diagrams-J3-incident-lifecycle.md) | J3 — Incident Lifecycle | Incident management, KEDB auto-suggest, problem management | 9, 10, 11 | P1-05, P1-07, P1-16 |
| [process-diagrams-J4-sap-error-surfacing.md](process-diagrams-J4-sap-error-surfacing.md) | J4 — SAP Error Surfacing | SAP event management (SM21/ST22), SAP connectivity via DestinationService | 12, 13 | P1-04, P1-08 |
| [process-diagrams-J5-sla-enforcement.md](process-diagrams-J5-sla-enforcement.md) | J5 — SLA Enforcement | SLA breach email notification (BullMQ), SLA timer lifecycle | 14, 15 | P1-05, P1-10 |
| [process-diagrams-J6-change-management.md](process-diagrams-J6-change-management.md) | J6 — Change Management | Normal Change Management — RFC, admin review, CAB approval, implementation | 16 | P1-06 |
| [process-diagrams-J7-service-request.md](process-diagrams-J7-service-request.md) | J7 — Service Request | Service catalog, approval workflow, agent fulfillment | 17 | P1-06 |
| [process-diagrams-J8-knowledge-management.md](process-diagrams-J8-knowledge-management.md) | J8 — Knowledge Management | Article lifecycle, embedding pipeline, semantic search (pgvector) | 18a, 18b | P1-16 |
| [process-diagrams-J-cross-overview.md](process-diagrams-J-cross-overview.md) | J-Cross — System Overview | Master diagram (all journeys), module interconnection map | 19, 20 | All |

---

## Diagram-to-File Quick Lookup

| Diagram # | Name | File |
|-----------|------|------|
| 1 | Auth Architecture | J1 |
| 2 | Onboard Flow | J1 |
| 3 | Auth Flow Using Keycloak | J1 |
| 4 | Access Control — Role Assignment | J2 |
| 5 | Combined Security Overview | J2 |
| 6 | Secrets Loading via SecretService | J2 |
| 7 | Audit Logging via AuditService | J2 |
| 8 | Security and Access Combined Workflow | J2 |
| 9 | Incident Management | J3 |
| 10 | Knowledge / KEDB Auto-Suggest | J3 |
| 11 | Problem Management | J3 |
| 12 | SAP Event Management (SM21/ST22) | J4 |
| 13 | SAP Connectivity via DestinationService | J4 |
| 14 | SLA Breach and Email Notification (BullMQ) | J5 |
| 15 | SLA Timer — Incident Lifecycle | J5 |
| 16 | Normal Change Management | J6 |
| 17 | Service Request Fulfillment | J7 |
| 18a | KB Article Lifecycle | J8 |
| 18b | KB Semantic Search | J8 |
| 19 | Master Diagram | J-Cross |
| 20 | Module Interconnection | J-Cross |

---

## Task ID-to-File Quick Lookup

| Task ID | Feature | Primary File(s) |
|---------|---------|-----------------|
| P1-01 | SAP IAS + XSUAA SSO | J1 |
| P1-02 | Identity Normalisation Layer | J1 |
| P1-04 | BTP Destination Service | J4 |
| P1-05 | Incident Management | J3, J5 |
| P1-06 | Service Request and Change Mgmt | J6, J7 |
| P1-07 | Problem Management | J3 |
| P1-08 | SAP Error Auto-Surfacing (SM21/ST22) | J4 |
| P1-09 | Access Control — Canonical Roles | J2 |
| P1-10 | Email Integration | J5 |
| P1-11 | Credential Store / SecretService | J2 |
| P1-12 | Audit Log / AuditService | J2 |
| P1-16 | Knowledge Management | J3, J8 |
| P2-01 | SAP TR Integration | J6 |
| P2-02 | SAP User Provisioning | J7 |
| P2-05 | SLA Engine + Business Calendar | J5 |
| P2-06 | Onboarding CLI | J1 |
| P2-07 | Data Privacy Compliance | J1 |
| P2-08 | SLA Policy Engine | J5 |
| P2-09 | CMDB | J6, J-Cross |

---

## Cross-Journey Dependencies

Some processes span multiple journeys. These cross-references are noted in each file's "Related Journey Files" section.

| Source Journey | Depends On | Reason |
|---------------|------------|--------|
| J3 (Incident) | J5 (SLA) | SLA timer starts at incident creation |
| J3 (Incident) | J8 (Knowledge) | KEDB auto-suggest uses the KB embedding pipeline |
| J4 (SAP Events) | J3 (Incident) | Exception events auto-create incident tickets |
| J4 (SAP Events) | J5 (SLA) | DestinationService also used for SLA calendar fetch |
| J5 (SLA) | J3 (Incident) | SLA monitoring operates on incident tickets |
| J6 (Change) | J7 (Service Request) | Service requests can trigger change records |
| J7 (Service Request) | J6 (Change) | Approved requests with system changes create RFCs |
| J8 (Knowledge) | J3 (Incident) | KEDB entries auto-suggested during incident creation |

---

## Related Artefact Indexes

| Artefact Type | Index File |
|---------------|-----------|
| ER Diagrams | `all-er-diagrams.md` |
| Use Case Diagrams | `all-usecase-diagrams.md` |
| Data Dictionary | `data-dictionary-INDEX.md` |
| Task Board | `ITSM_Developer_Task_Board_v6.xlsx` |
| ADRs | `/docs/adr/ADR-001.md` through `ADR-008.md` |
