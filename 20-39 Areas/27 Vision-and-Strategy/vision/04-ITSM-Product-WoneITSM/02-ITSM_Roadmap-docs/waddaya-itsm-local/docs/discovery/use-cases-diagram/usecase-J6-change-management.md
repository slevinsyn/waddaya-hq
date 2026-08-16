---
document: Wone-ITSM — J6 Change Management Use Case Diagrams
journey: J6
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-06, P1-12, P2-01, P2-09
---

# J6 — Change Management

> **Canonical roles used:** EndUser, Admin, TeamLead, Agent, TenantAdmin, System
> **External systems:** SAP System (transport request movement and status sync)
> **Related journeys:** J3 (linked incidents), J3-Problem (linked problems), J-Cross (affected CIs), J2-C (workflow engine powers change approval)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J6-A: Change Request Lifecycle

### Description

Covers the complete change management lifecycle from submission through CAB approval and implementation. EndUser submits a change request (Request for Change) describing the proposed change, its business justification, risk assessment, and rollback plan. Admin reviews the change request for completeness and performs a risk assessment scoring impact, likelihood, and complexity. TeamLead and Admin with CAB (Change Advisory Board) permission approve or reject the change — approval is a multi-step workflow: technical review by Admin, then CAB vote by TeamLead + Admin. Once approved, Agent creates implementation tasks (sub-tasks within the change record), executes each task, and documents the rollback plan. Agent views the change list and change calendar (timeline view of scheduled changes to detect conflicts).

### Actors

- **EndUser** — submits change request
- **Admin** — reviews request, assesses risk, approves/rejects (CAB)
- **TeamLead** — approves/rejects (CAB)
- **Agent** — views change list and calendar, creates and executes implementation tasks

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Submit Change Request (RFC) | EndUser | /changes/create | P1-06 |
| 2 | View Change List | Agent, Admin, TeamLead | /changes/list | P1-06 |
| 3 | View Change Calendar | Agent, Admin, TeamLead | /changes/calendar | P1-06 |
| 4 | Review Change Request | Admin | /changes/:changeId/details | P1-06 |
| 5 | Assess Risk | Admin | /changes/:changeId/risk-assessment | P1-06 |
| 6 | Approve/Reject Change (CAB) | TeamLead, Admin | /changes/:changeId/approval | P1-06 |
| 7 | Create Implementation Tasks | Agent | /changes/:changeId/tasks | P1-06 |
| 8 | Execute Implementation Task | Agent | /changes/:changeId/implementation | P1-06 |

```mermaid
%% Diagram: J6-A Change Request Lifecycle | Journey: J6 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    EU(["EndUser"])
    AD(["Admin"])
    TL(["TeamLead"])
    AG(["Agent"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Submit Change\nRequest (RFC)"]
        UC2["View\nChange List"]
        UC3["View\nChange Calendar"]
        UC4["Review\nChange Request"]
        UC5["Assess Risk"]
        UC6["Approve/Reject\nChange (CAB)"]
        UC7["Create\nImplementation Tasks"]
        UC8["Execute\nImplementation Task"]
    end

    EU --> UC1
    AD --> UC2
    AD --> UC3
    AD --> UC4
    AD --> UC5
    AD --> UC6
    TL --> UC2
    TL --> UC3
    TL --> UC6
    AG --> UC2
    AG --> UC3
    AG --> UC7
    AG --> UC8
```

---

## J6-B: Rollback, Transport Requests & Linking

### Description

Covers rollback procedures, SAP transport request integration, cross-entity linking, and post-implementation review. Agent documents the rollback plan before implementation begins and executes it if the change fails. Agent links SAP transport requests (TRs) to the change record — on change approval, the system triggers TR movement through the SAP transport landscape via BullMQ async job, and continuously syncs TR status back from the SAP system. Agent links changes to affected CIs, related incidents, and related problems for full traceability. Admin and TeamLead conduct the Post Implementation Review (PIR) to confirm the change achieved its objectives. Agent views change history and audit log. Admin closes the change record when PIR is complete.

### Actors

- **Agent** — documents/executes rollback, links TRs, links to CIs/incidents/problems, views history and audit log
- **Admin** — documents rollback, conducts PIR, closes change record
- **TeamLead** — conducts PIR
- **TenantAdmin** — views change audit log
- **System** (inside boundary) — triggers TR movement, syncs TR status
- **External: SAP System** — target of TR movement

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Document Rollback Plan | Agent, Admin | /changes/:changeId/rollback-plan | P1-06 |
| 2 | Execute Rollback | Agent | /changes/:changeId/rollback-plan | P1-06 |
| 3 | Link Transport Requests | Agent | /changes/:changeId/transport-requests | P2-01 |
| 4 | Trigger TR Movement | System | — | P2-01 |
| 5 | Sync TR Status | System | — | P2-01 |
| 6 | Link to Affected CI | Agent | /changes/:changeId/affected-cis | P2-09 |
| 7 | Link to Incidents | Agent | /changes/:changeId/linked-incidents | P1-06 |
| 8 | Link to Problems | Agent | /changes/:changeId/linked-problems | P1-06 |
| 9 | Conduct Post Implementation Review | Admin, TeamLead | /changes/:changeId/pir | P1-06 |
| 10 | Close Change Record | Admin | /changes/:changeId/details | P1-06 |
| 11 | View Change History | Agent | /changes/:changeId/history | P1-06 |
| 12 | View Change Audit Log | Agent, TenantAdmin | /changes/:changeId/audit-log | P1-12 |

```mermaid
%% Diagram: J6-B Rollback, Transport Requests & Linking | Journey: J6 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    AD(["Admin"])
    TL(["TeamLead"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Document\nRollback Plan"]
        UC2["Execute\nRollback"]
        UC3["Link Transport\nRequests"]
        UC4["Trigger TR\nMovement"]
        UC5["Sync\nTR Status"]
        UC6["Link to\nAffected CI"]
        UC7["Conduct Post\nImplementation Review"]
        UC8["Close\nChange Record"]
    end

    ExtSAP{{"SAP System"}}

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC6
    AD --> UC1
    AD --> UC7
    AD --> UC8
    TL --> UC7

    UC3 -->|"«include»"| UC4
    UC4 --> ExtSAP
    UC5 --> ExtSAP
```

> **Additional use cases** in scope: Link to Incidents, Link to Problems, View Change History, View Change Audit Log — extend the linking and traceability scope of J6-B.

---

## J6 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J6-A: Change Request Lifecycle | 8 | EndUser, Admin, TeamLead, Agent |
| J6-B: Rollback, Transport Requests & Linking | 12 | Agent, Admin, TeamLead, System |
| **Total** | **20** | |
