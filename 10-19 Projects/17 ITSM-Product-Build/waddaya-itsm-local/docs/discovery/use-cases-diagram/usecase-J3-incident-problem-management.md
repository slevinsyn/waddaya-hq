---
document: Wone-ITSM — J3 Incident & Problem Management Use Case Diagrams
journey: J3
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-05, P1-07, P1-12, P1-16, P2-03, P2-09
---

# J3 — Incident & Problem Management

> **Canonical roles used:** EndUser, Agent, TeamLead, TenantAdmin, System
> **External systems:** SAP System (CI data for affected-CIs linking)
> **Related journeys:** J5 (SLA timer starts on incident creation), J8 (KB suggestions, KEDB auto-suggest), J-Cross (affected CI linking), J6 (linked changes)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J3-A: Incident Creation & EndUser Actions

### Description

Covers the end-user side of incident management. EndUser creates an incident by filling in the ticket form (summary, description, urgency, impact, affected service). During creation, the system automatically performs semantic search against the knowledge base and KEDB, surfacing relevant articles inline — if a KB suggestion resolves the issue, the EndUser can cancel the ticket as self-resolved without consuming agent capacity. After submission, the system auto-calculates priority from the urgency × impact matrix and starts the SLA timer. The AI classification engine (Phase 2) optionally classifies the ticket and auto-routes it to the appropriate resolver group. EndUser can view their own incidents, track status, add comments, and attach files.

### Actors

- **EndUser** — creates incidents, views KB suggestions, cancels self-resolved, tracks status, adds comments and attachments
- **System** (inside boundary) — calculates priority, starts SLA timer, auto-classifies, auto-routes

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create Incident | EndUser | /incidents/create | P1-05 |
| 2 | View KB Suggestions | EndUser | /incidents/create (inline) | P1-16 |
| 3 | Cancel Ticket (Self-Resolved) | EndUser | /incidents/create (inline) | P1-05 |
| 4 | View My Incidents | EndUser | /incidents/my-incidents | P1-05 |
| 5 | Track Incident Status | EndUser | /incidents/:incidentId/details | P1-05 |
| 6 | Calculate Priority | System | — | P1-05 |
| 7 | Start SLA Timer | System | — | P1-05, P2-08 |
| 8 | Auto-Classify Ticket | System | — | P2-03 |

```mermaid
%% Diagram: J3-A Incident Creation & EndUser Actions | Journey: J3 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Create Incident"]
        UC2["View KB\nSuggestions"]
        UC3["Cancel Ticket\n(Self-Resolved)"]
        UC4["View\nMy Incidents"]
        UC5["Track\nIncident Status"]
        UC6["Calculate\nPriority"]
        UC7["Start\nSLA Timer"]
        UC8["Auto-Classify\nTicket"]
    end

    EU --> UC1
    EU --> UC4
    EU --> UC5

    UC1 -->|"«extend»"| UC2
    UC2 -->|"«extend»"| UC3
    UC1 -->|"«include»"| UC6
    UC1 -->|"«include»"| UC7
    UC1 -->|"«extend»"| UC8
```

---

## J3-B: Agent Ticket Management

### Description

Covers the agent's day-to-day ticket work. Agent views the incident list (filterable by assignment group, priority, status, SLA state), opens incident details, updates ticket fields (status, assignment, notes), adds comments and attachments, and resolves incidents. The incident timeline shows a chronological view of all state changes, comments, and system events. AI suggestions (Phase 2) present auto-classification results with confidence scores that the agent can accept or reject. The agent can link incidents to related problems, changes, KB articles, and affected CIs from the CMDB, building the cross-referencing graph that powers root cause analysis and impact assessment.

### Actors

- **Agent** — views list, views details, updates tickets, adds comments/attachments, resolves, views timeline, views AI suggestions
- **EndUser** — adds comments and attachments to own tickets

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View Incident List | Agent | /incidents/list | P1-05 |
| 2 | View Incident Details | Agent | /incidents/:incidentId/details | P1-05 |
| 3 | Update Ticket | Agent | /incidents/:incidentId/details | P1-05 |
| 4 | Add Comment | Agent, EndUser | /incidents/:incidentId/comments | P1-05 |
| 5 | Add Attachment | Agent, EndUser | /incidents/:incidentId/attachments | P1-05 |
| 6 | Resolve Incident | Agent | /incidents/:incidentId/details | P1-05 |
| 7 | View Incident Timeline | Agent | /incidents/:incidentId/timeline | P1-05 |
| 8 | View AI Suggestions | Agent | /incidents/:incidentId/ai-suggestions | P2-03 |

```mermaid
%% Diagram: J3-B Agent Ticket Management | Journey: J3 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["View\nIncident List"]
        UC2["View\nIncident Details"]
        UC3["Update Ticket"]
        UC4["Add Comment"]
        UC5["Add Attachment"]
        UC6["Resolve Incident"]
        UC7["View Incident\nTimeline"]
        UC8["View AI\nSuggestions"]
    end

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC5
    AG --> UC6
    AG --> UC7
    AG --> UC8
    EU --> UC4
    EU --> UC5
```

---

## J3-C: Incident Linking, Escalation & Bulk Operations

### Description

Covers cross-entity linking, escalation workflows, and bulk operations. Agent links incidents to problems (enabling root cause tracking), changes (connecting incidents to planned fixes), KB articles (documenting resolution knowledge), and affected CIs from the CMDB (enabling impact analysis). Agent and TeamLead perform bulk actions (bulk reassign, bulk status change, bulk priority update) on filtered incident sets. TeamLead handles escalations (functional and hierarchical), reassigns incidents between agents or resolver groups, and monitors unassigned and team queues. The activity stream provides a unified feed of all incident-related events.

### Actors

- **Agent** — links to problem/change/KB/CI, performs bulk actions, views activity stream, views history and audit log
- **TeamLead** — escalates, reassigns, views queues, performs bulk actions
- **TenantAdmin** — views incident audit log

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Link to Problem | Agent | /incidents/:incidentId/linked-problems | P1-07 |
| 2 | Link to Change | Agent | /incidents/:incidentId/linked-changes | P1-06 |
| 3 | Link to KB Article | Agent | /incidents/:incidentId/linked-kb | P1-16 |
| 4 | Link to Affected CI | Agent | /incidents/:incidentId/affected-cis | P2-09 |
| 5 | Perform Bulk Actions | Agent, TeamLead | /incidents/bulk-actions | P1-05 |
| 6 | Escalate Incident | TeamLead | /incidents/escalations | P1-05 |
| 7 | Reassign Incident | TeamLead | /incidents/:incidentId/details | P1-05 |
| 8 | View Unassigned Queue | TeamLead | /incidents/unassigned | P1-05 |
| 9 | View Team Queue | TeamLead | /incidents/queues | P1-05 |
| 10 | View Incident History | Agent | /incidents/:incidentId/history | P1-05 |
| 11 | View Incident Audit Log | Agent, TenantAdmin | /incidents/:incidentId/audit-log | P1-12 |
| 12 | View Activity Stream | Agent | /incidents/:incidentId/activity-stream | P1-05 |
| 13 | Auto-Route to Resolver Group | System | — | P2-03 |

```mermaid
%% Diagram: J3-C Incident Linking, Escalation & Bulk | Journey: J3 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    TL(["TeamLead"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Linking ["Cross-Entity Linking"]
            UC1["Link to\nProblem"]
            UC2["Link to\nChange"]
            UC3["Link to\nKB Article"]
            UC4["Link to\nAffected CI"]
        end
        UC5["Perform\nBulk Actions"]
        UC6["Escalate\nIncident"]
        UC7["Reassign\nIncident"]
        UC8["View\nUnassigned Queue"]
    end

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC5
    TL --> UC5
    TL --> UC6
    TL --> UC7
    TL --> UC8
```

> **Additional use cases** in scope: View Team Queue, View Incident History, View Incident Audit Log, View Activity Stream, Auto-Route to Resolver Group (System «include» from Auto-Classify in J3-A).

---

## J3-Problem: Problem Record Lifecycle

### Description

Covers the full problem management lifecycle. Agent creates problem records to investigate the root cause behind one or more related incidents, linking those incidents to the problem. Root cause analysis (RCA) is performed using a pre-populated template with structured fields (timeline, 5-whys, contributing factors, corrective actions). Agent documents workarounds as interim solutions before a permanent fix is available. When a root cause is confirmed and a known error pattern is identified, Agent creates a KEDB entry — KEDB entries are stored as a KB article category and are searchable through the semantic search pipeline in J8. Agent links problems to affected CIs from the CMDB for impact mapping. TeamLead reviews RCA quality and approves KEDB publication. Problems are closed only when a permanent fix or documented workaround is in place.

### Actors

- **Agent** — creates problem records, links incidents, performs RCA, documents workarounds, creates KEDB entries, links to CIs, views history and audit log
- **TeamLead** — reviews RCA, closes problems
- **TenantAdmin** — views problem audit log

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create Problem Record | Agent | /problems/create | P1-07 |
| 2 | Link Incidents to Problem | Agent | /problems/:problemId/linked-incidents | P1-07 |
| 3 | Perform Root Cause Analysis | Agent | /problems/:problemId/rca | P1-07 |
| 4 | Document Workaround | Agent | /problems/:problemId/workarounds | P1-07 |
| 5 | Create KEDB Entry | Agent | /problems/:problemId/known-errors | P1-07, P1-16 |
| 6 | Link to Affected CI | Agent | /problems/:problemId/affected-cis | P2-09 |
| 7 | View Problem List | Agent, TeamLead | /problems/list | P1-07 |
| 8 | Close Problem (Permanent Fix) | Agent, TeamLead | /problems/:problemId/details | P1-07 |
| 9 | View Problem History | Agent | /problems/:problemId/history | P1-07 |
| 10 | View Problem Audit Log | Agent, TenantAdmin | /problems/:problemId/audit-log | P1-12 |

```mermaid
%% Diagram: J3-Problem Problem Record Lifecycle | Journey: J3 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    TL(["TeamLead"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Create\nProblem Record"]
        UC2["Link Incidents\nto Problem"]
        UC3["Perform Root\nCause Analysis"]
        UC4["Document\nWorkaround"]
        UC5["Create\nKEDB Entry"]
        UC6["Link to\nAffected CI"]
        UC7["View\nProblem List"]
        UC8["Close Problem\n(Permanent Fix)"]
    end

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC5
    AG --> UC6
    AG --> UC7
    AG --> UC8
    TL --> UC7
    TL --> UC8
```

---

## J3 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J3-A: Incident Creation & EndUser Actions | 8 | EndUser, System |
| J3-B: Agent Ticket Management | 8 | Agent, EndUser |
| J3-C: Linking, Escalation & Bulk | 13 | Agent, TeamLead |
| J3-Problem: Problem Record Lifecycle | 10 | Agent, TeamLead |
| **Total** | **39** | |
