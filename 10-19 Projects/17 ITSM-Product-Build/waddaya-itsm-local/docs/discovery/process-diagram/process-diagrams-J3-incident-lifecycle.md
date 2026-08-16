# Wone-ITSM — Process Diagrams: J3 Incident Lifecycle

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J3 — Incident Lifecycle
**Scope:** Incident management, KEDB auto-suggest, problem management
**Task IDs:** P1-05, P1-07, P1-16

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
## 9. J3 Incident Management Process Diagram

---
diagram: Incident Management
journey: J3
version: 3
type: process
tasks: P1-05
---

### Description

Full ITIL Incident Management lifecycle from the moment a user experiences an issue through to ticket closure or reopening.

**Incident Creation:** When a user experiences an issue, they create an incident ticket. The AI classification engine auto-assigns category and subcategory. Urgency and impact are assessed separately, and priority is auto-calculated from the Urgency x Impact matrix (P1-05: "Priority matrix auto-calculates from Urgency x Impact"). The SLA timer starts immediately upon creation.

**Self-Service Deflection:** Before formal submission, the system searches the KEDB and Knowledge Base for relevant articles. If the user finds a solution in the suggested articles, the incident is cancelled (no ticket enters the queue). This deflection flow is detailed in Diagram 10.

**Ticket Lifecycle:** If no self-service resolution is found, the ticket is submitted with status NEW. The Assignment Engine auto-assigns to a resolver group (assigned_group FK → ResolverGroup), and an individual agent picks up or is manually assigned within the group (assigned_to FK → User). The agent starts work (status IN PROGRESS). If the issue is not resolved, escalation rules trigger assignment to a TeamLead or higher-tier group. When resolved, the ticket enters RESOLVED status and awaits user confirmation. If confirmed, it moves to CLOSED. If the user disagrees, the ticket reopens to IN PROGRESS.

All status transitions are logged via AuditService. The KEDB auto-suggest subprocess is split to Diagram 10 to stay within the 12-node limit.

```mermaid
%% Diagram: Incident Management | Journey: J3 | Version: 3
flowchart TD
    subgraph Incident_Creation["Incident Creation"]
        A(["User Experiences\nIssue"]) --> B["Create Incident\nTicket"]
        B --> C["Auto Classification"]
        C --> D["Assess Urgency\nand Impact"]
        D --> E["Calculate Priority\n(Urgency x Impact)"]
        E --> F["Set SLA Timer"]
    end

    subgraph Self_Service["Self-Service Deflection"]
        F --> G["Search KEDB / KB"]
        G --> H["Suggest Knowledge\nArticles"]
        H --> I{"User Found\nSolution?"}
        I -->|"Yes"| J(["Incident\nCancelled"])
    end

    subgraph Ticket_Lifecycle["Ticket Lifecycle"]
        I -->|"No"| K["Submit Incident\nStatus: NEW"]
        K --> L["Assignment Engine\nAuto Assign"]
        L --> M["Resolver Group\nAgent Starts Work"]
        M --> N["Status:\nIN PROGRESS"]
        N --> O{"Issue\nResolved?"}
        O -->|"No"| P["Escalation Rule\nTeam Lead / Higher Tier"]
        P --> N
        O -->|"Yes"| Q["Status:\nRESOLVED"]
        Q --> R{"User\nConfirmation"}
        R -->|"Confirmed"| S(["Status:\nCLOSED"])
        R -->|"Reopen"| N
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class D,E highlight
    class I,O,R decision
```

---

## 10. J3 Knowledge / KEDB Auto-Suggest Process Diagram

---
diagram: KEDB Auto-Suggest
journey: J3
version: 3
type: process
tasks: P1-16, P1-07
---

### Description

Semantic search subprocess triggered during incident creation. When a user opens the incident form and types an issue description, the system converts that text into a 384-dimension vector embedding using the all-MiniLM-L6-v2 model and runs a similarity search against pgvector (ADR-003). The search covers three document types per P1-16: KB articles, KEDB entries, and SAP Notes.

If relevant matches are found, the system displays suggested articles. If the user finds a solution in the suggestions, the incident is cancelled — the user no longer needs to create a ticket. If the user does not find a solution, they proceed with incident creation as normal (see Diagram 9).

Known Error Records are not created during self-service resolution. Known Errors are produced during the Problem Management RCA workflow (Diagram 11), not during incident self-service deflection.

```mermaid
%% Diagram: KEDB Auto-Suggest | Journey: J3 | Version: 3
flowchart LR
    subgraph Auto_Suggest["J3 Knowledge / KEDB Auto-Suggest"]
        A(["User Opens\nIncident Form"]) --> B["User Types Issue\nDescription"]
        B --> C["Convert Description\nto Vector Embedding"]
        C --> D["Search KB + KEDB\n+ SAP Notes\n(pgvector)"]
        D --> E{"Relevant Match\nFound?"}
        E -->|"No"| F(["Proceed With\nIncident Creation"])
        E -->|"Yes"| G["Display Suggested\nKB / KEDB Articles"]
        G --> H{"User Solved\nIssue?"}
        H -->|"Yes"| I(["Incident\nCancelled"])
        H -->|"No"| F
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class C,D highlight
    class E,H decision
```

**Notes:**
- Embedding model: all-MiniLM-L6-v2 (384 dimensions).
- Vector store: pgvector extension on PostgreSQL (ADR-003), searching KBChunk.embedding column.
- document_type filter values: KB, KEDB, SAP_NOTE.

---

## 11. J3 Problem Management Process Diagram

---
diagram: Problem Management
journey: J3
version: 3
type: process
tasks: P1-07
---

### Description

Problem management lifecycle following ITIL v4 practices. Problem management is triggered when multiple incidents sharing the same category, subcategory, or affected CI are detected, suggesting a common underlying cause.

**Detection:** Pattern analysis identifies repeated issues across incidents. When confirmed, a Problem Record is created with fields: title, status (Open), linked_incident_ids, ci_id.

**Investigation:** The problem is assigned to an Agent or TeamLead with appropriate permissions. The assignee conducts root cause analysis through deep investigation. If the root cause is not found, investigation continues iteratively.

**Resolution:** Once the root cause is found, it is documented in the RootCauseAnalysis entity (fields: root_cause, workaround, permanent_fix). A Known Error Record (KEDBEntry) is created with error_signature, root_cause_summary, workaround, linked_problem_id, and kb_article_id. A corresponding KEDB article is published so that future incidents with the same error pattern receive auto-suggestions (see Diagram 10). The problem record is linked to all affected incidents, a permanent fix is implemented, and the problem is closed.

Closure guard: a permanent fix or accepted workaround must be on record before the problem can be closed (P1-07 acceptance criteria).

```mermaid
%% Diagram: Problem Management | Journey: J3 | Version: 3
flowchart TD
    subgraph Detection["Problem Detection"]
        A(["Multiple Incidents\nDetected"]) --> B["Pattern Analysis"]
        B --> C["Repeated Issue\nConfirmed"]
        C --> D["Create Problem\nRecord"]
    end

    subgraph Investigation["Root Cause Analysis"]
        D --> E["Assign to Agent\n/ TeamLead"]
        E --> F["Root Cause\nAnalysis"]
        F --> G["Deep\nInvestigation"]
        G --> H{"Root Cause\nFound?"}
        H -->|"No"| G
    end

    subgraph Resolution["Resolution and Closure"]
        H -->|"Yes"| I["Document\nRoot Cause"]
        I --> J["Create Known\nError Record"]
        J --> K["Create KEDB\nArticle"]
        K --> L["Link Problem\nto Incidents"]
        L --> M["Implement\nPermanent Fix"]
        M --> N(["Close Problem\nRecord"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class E highlight
    class H decision
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-05 | Incident Management | 9 |
| P1-07 | Problem Management | 10, 11 |
| P1-16 | Knowledge Management (KEDB Auto-Suggest) | 10 |

## Related Journey Files

- SLA timer triggered at incident creation → see [J5 SLA Enforcement](process-diagrams-J5-sla-enforcement.md)
- Knowledge articles and KEDB search pipeline → see [J8 Knowledge Management](process-diagrams-J8-knowledge-management.md)
