---
document: Wone-ITSM — Use Case Diagram Index
version: 1
type: use-case-index
date: 2026-03-21
authority: Task Board v6, Navigation v2, Data Dictionary v5, ADR-001–ADR-008, P1-09 Canonical Role Model
---

# Wone-ITSM — Use Case Diagram Index

This index lists all per-journey use case diagram files. Each file is self-contained with its own diagrams, actor tables, use case tables, and descriptions.

---

## Canonical Role Model (P1-09)

Every actor across all use case diagrams is one of these six canonical roles or "System" for internal automated processes.

| Canonical Role | Scope | Description |
|---|---|---|
| **WaddayaPlatformAdmin** | Global | Waddaya staff. Manages tenants, IdP config, platform secrets, platform audit logs. |
| **TenantAdmin** | Tenant | Customer admin. Manages roles, service catalog, SLA policies, data privacy, workflows, feature flags, billing. |
| **Admin** | Tenant | Department-level admin. Reviews changes, manages resolver groups, manages notification rules. |
| **TeamLead** | Tenant | Team supervisor. Handles escalations, CAB approval, SLA compliance monitoring, analytics review. |
| **Agent** | Tenant | Support agent. Works tickets, resolves incidents, creates KB articles, executes implementation tasks. |
| **EndUser** | Tenant | Requester. Creates incidents, submits service requests, browses KB, tracks own tickets, gives consent. |
| **System** | Internal | Automated processes inside the Wone-ITSM boundary: polling, SLA timers, embedding pipeline, BullMQ workers, classification engine. |

## External Systems (Path-Agnostic per ADR-002)

| Interface Name | Description |
|---|---|
| Identity Provider | Authentication via IdentityService (IAS on Path 1, Keycloak on Path 2, Local Auth on Path 2-minimal) |
| SecretService | Secrets management (BTP Credential Store on Path 1, encrypted .env.vault on Path 2) |
| AuditService | Tamper-proof audit logging (BTP Audit Log on Path 1, PostgreSQL hash-chain on Path 2) |
| DestinationService | SAP connectivity (BTP Destination Service on Path 1, self-managed sap_destinations table on Path 2) |
| SAP System | Target SAP system for RFC/HTTP calls, SM21/ST22 polling, transport requests, factory calendar, auto-discovery |
| SMTP Server | Email delivery endpoint |

---

## Journey Files

| File | Journey | Diagrams | Use Cases | Primary Actors |
|---|---|---|---|---|
| `usecase-J1-tenant-onboarding.md` | J1 — Tenant Onboarding | J1-A, J1-B | 16 | WaddayaPlatformAdmin, TenantAdmin, EndUser |
| `usecase-J2-platform-administration.md` | J2 — Platform Administration | J2-A through J2-E | 37 | WaddayaPlatformAdmin, TenantAdmin, Admin |
| `usecase-J3-incident-problem-management.md` | J3 — Incident & Problem Management | J3-A, J3-B, J3-C, J3-Problem | 39 | EndUser, Agent, TeamLead |
| `usecase-J4-sap-destination-event.md` | J4 — SAP Destination & Event Management | J4-A, J4-B, J4-C | 25 | TenantAdmin, Admin, Agent, TeamLead |
| `usecase-J5-sla-enforcement.md` | J5 — SLA Enforcement & Notification | J5-A, J5-B | 20 | TenantAdmin, Agent, TeamLead, EndUser |
| `usecase-J6-change-management.md` | J6 — Change Management | J6-A, J6-B | 20 | EndUser, Admin, TeamLead, Agent |
| `usecase-J7-service-request.md` | J7 — Service Request Management | J7-A, J7-B | 19 | EndUser, TeamLead, Admin, Agent |
| `usecase-J8-knowledge-management.md` | J8 — Knowledge Management | J8-A, J8-B | 19 | Agent, TeamLead, TenantAdmin, EndUser |
| `usecase-J-cross-cmdb.md` | J-Cross — CMDB | 2 diagrams | 12 | TenantAdmin, Admin, Agent |
| **Total** | **9 journeys** | **22 diagrams** | **~207** | **6 canonical roles + System** |

---

## Diagram Conventions (All Files)

- **System boundary** labelled "Wone-ITSM" — all System processes live inside this box.
- **External actors** (canonical roles) outside the system boundary on the left.
- **External systems** outside the system boundary on the right.
- **«include»** for mandatory sub-flows. **«extend»** for optional/conditional flows.
- Mermaid `flowchart LR` with stadium-shaped actor nodes, rounded rectangle use cases inside the Wone-ITSM subgraph, hexagonal external system nodes.
- Diagrams exceeding 8 use cases per actor group are split by functional cluster with cross-reference notes.
- Neutral grayscale palette: `fill:#f9f9f9,stroke:#333` default, `fill:#e8e8e8,stroke:#111` highlight.

---

## Cross-Reference: Task Board ID → Journey

| Task ID | Feature | Primary Journey | Secondary Journeys |
|---|---|---|---|
| P1-01 | SAP IAS + XSUAA SSO | J1 | — |
| P1-02 | Identity Normalisation Layer | J1 | J2 (access control) |
| P1-04 | Destination Service Integration | J4 | J6 (TR movement), J-Cross (auto-discovery) |
| P1-05 | Incident Management | J3 | J5 (SLA timer) |
| P1-06 | Service Request & Change Management | J6, J7 | J2 (catalog admin) |
| P1-07 | Problem Management | J3 | J8 (KEDB) |
| P1-08 | SAP Error Auto-Surfacing | J4 | J3 (auto-created incidents) |
| P1-09 | Canonical Role Model | J1, J2 | All journeys |
| P1-10 | Email Integration | J5 | J2 (notification admin) |
| P1-11 | Credential Store Integration | J2 | — |
| P1-12 | Audit Log Service Integration | J2 | All journeys (audit log views) |
| P1-16 | Knowledge Management | J8 | J3 (KB suggestions), J3 (KEDB) |
| P1-21 | Workflow Engine | J2 | J3, J6, J7 (workflow execution) |
| P2-01 | Transport Request Integration | J6 | — |
| P2-02 | SAP User Provisioning | J7 | — |
| P2-03 | AI Ticket Classification | J3 | — |
| P2-05 | SLA with SAP Business Calendar | J5 | — |
| P2-06 | Onboarding Automation CLI | J1 | — |
| P2-07 | Data Privacy Compliance | J1, J2 | — |
| P2-08 | SLA Policy Engine | J5 | J2 (item SLA config) |
| P2-09 | CMDB | J-Cross | J3, J6 (affected CIs) |

---

*Index generated 2026-03-21. See individual journey files for full diagrams and descriptions.*
