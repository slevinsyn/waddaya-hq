# Wone-ITSM — Process Diagrams: J-Cross System Overview

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J-Cross — System Overview
**Scope:** Master system diagram (all journeys interconnected), module interconnection map
**Task IDs:** All

---

## Conventions

**Path-Agnostic Service Names (ADR-002):** All diagrams use interface names rather than BTP-specific service names.

| Interface Name | Path 1 Implementation | Path 2 Implementation |
|---|---|---|
| SecretService | BTP Credential Store REST API | Encrypted .env.vault decrypted at startup with master key from OS keyring |
| AuditService | BTP Audit Log Service via @sap/audit-logging (tamper-proof, SAP-managed) | PostgreSQL audit_log table, insert-only DB user, SHA-256 hash chain (tamper-evident) |
| DestinationService | BTP Destination Service + Cloud Connector | Self-managed sap_destinations table, credentials via SecretService |

**Canonical Roles (P1-09):** WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser.

> Full conventions and cross-journey index: [process-diagrams-INDEX.md](process-diagrams-INDEX.md)

---
## 19. Master Diagram

---
diagram: Master System Overview
journey: All
version: 3
type: process
tasks: All
---

### Description

Comprehensive system overview showing all journeys interconnected. This diagram is the stakeholder-facing artifact used for kickoffs, presentations, and ARC/FTR review packages. It exceeds the standard 12-node limit by design — it is an intentional overview, not a developer implementation diagram. Individual journey diagrams (1–18 above) are the developer-facing references.

**Key flows visible in the master diagram:**

The onboarding path flows from the CLI through environment validation, tenant record creation, PostgreSQL schema provisioning, default config seeding, and identity provider setup. The authentication method selection branches across Local Auth, Keycloak, and SAP IAS, each producing its own token type that feeds into the Identity Normalisation Layer.

The INL performs token validation, attribute extraction, role mapping, and (on first login) consent capture per DPDPA/Kenya DPA. After normalised token issuance, the user session is created and the canonical role model is loaded.

From the user session, the four primary ITIL processes are accessible: Search Knowledge Base (semantic search via pgvector), Create Change Request (RFC → CAB workflow), Submit Service Request (catalog-driven), and Create Incident (with AI classification). Each process connects to its supporting engines: the AI Engine (ticket classification, category/priority assignment, resolver group suggestion, SLA policy suggestion), the SLA Policy Engine (policy resolution, business calendar check, business hours timer), and the SAP Event Pipeline (SM21/ST22 polling, event classification, suppression rules, threshold checks).

The Knowledge/AI Engine powers the embedding pipeline: articles are chunked, embeddings generated, vectors stored, and RAG-based answer generation serves agent suggestions.

The "Phase 2" label at the bottom marks scope boundaries between Phase 1 deliverables and Phase 2 features.

*(This diagram is maintained as the PDF page 19 visual artifact. Its complexity exceeds Mermaid's practical layout limits and is best consumed as the original visual.)*

---

## 20. Module Interconnection

---
diagram: Module Interconnection
journey: All
version: 3
type: process
tasks: All
---

### Description

Cross-module reference diagram showing how the six core ITSM modules are deeply interconnected. Each module both produces and consumes data from the others, which is why ITSM is built as a unified platform with a shared data model rather than six separate applications.

- **Incident ↔ Problem:** Multiple incidents can be linked to a single problem record. When the problem is resolved, all linked incidents benefit from the resolution.
- **Problem ↔ KEDB:** Root cause analysis produces Known Error Database entries that are auto-suggested during future incident creation (Diagram 10).
- **KEDB ↔ Knowledge Base:** KEDB entries are a document_type within the shared KB embedding pipeline (pgvector). The same search infrastructure serves both article types.
- **Knowledge Base ↔ Service Request:** KB articles provide self-service deflection before service requests are submitted, reducing the fulfillment queue.
- **Service Request ↔ Change:** Approved service requests that require system modifications create linked Change Records for CAB approval.
- **Change ↔ CMDB:** Changes link to affected Configuration Items. CMDB tracks which CIs were modified by which changes, providing impact analysis.
- **CMDB ↔ Incident:** When an incident is created, affected CIs are linked. CMDB impact analysis shows which services are affected by the incident.

```mermaid
%% Diagram: Module Interconnection | Journey: All | Version: 3
flowchart LR
    INC["Incident"] <-->|"Linked Incidents"| PROB["Problem"]
    PROB <-->|"Known Errors"| KEDB["KEDB"]
    KEDB <-->|"Articles"| KB["Knowledge\nBase"]
    KB <-->|"Self-Service\nDeflection"| SR["Service\nRequest"]
    SR <-->|"Implementation\nTasks"| CHG["Change"]
    CHG <-->|"Affected CIs"| CMDB["CMDB"]
    CMDB <-->|"Impacted\nServices"| INC

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
```

---


---

## Cross-Reference

This file covers the system-level overview diagrams. Every Task ID is represented here at the summary level. For detailed process flows, see the individual journey files listed in the [Index](process-diagrams-INDEX.md).
