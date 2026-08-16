---
document: Wone-ITSM — J5 SLA Enforcement & Notification Use Case Diagrams
journey: J5
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-05, P1-10, P2-05, P2-08
---

# J5 — SLA Enforcement & Notification

> **Canonical roles used:** TenantAdmin, TeamLead, Agent, EndUser, System
> **External systems:** SAP System (factory calendar data)
> **Related journeys:** J3 (SLA timer starts on incident creation), J2-C (item-level SLA policy config), J4-A (DestinationService for SAP calendar fetch)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J5-A: SLA Policy Configuration

### Description

Covers the TenantAdmin-facing SLA policy engine configuration. TenantAdmin creates and edits SLA policies defining response time and resolution time targets per priority level. The policy matrix maps Priority × Service Category combinations to specific SLA policies, enabling differentiated service levels (e.g., Critical incidents on a Production SAP system get a 15-minute response target, while Low priority on a Dev system gets 24 hours). Escalation thresholds define percentage milestones (e.g., 50%, 75%, 90% of SLA elapsed) and the actions triggered at each threshold: email warning, auto-escalate to TeamLead, or auto-reassign. Business hours configuration defines working hours per day of week, and holiday configuration lists non-working days — both feed into the SLA timer's pause/resume logic. The simulation tool lets TenantAdmin run what-if scenarios to verify policy behaviour before applying to live tickets.

### Actors

- **TenantAdmin** — creates/edits SLA policies, configures policy matrix, configures escalation thresholds, configures business hours and holidays, runs SLA simulations

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create/Edit SLA Policy | TenantAdmin | /sla/policies | P2-08 |
| 2 | Configure Policy Matrix | TenantAdmin | /sla/policy-matrix | P2-08 |
| 3 | Configure Escalation Thresholds | TenantAdmin | /sla/escalations | P2-08 |
| 4 | Configure Business Hours | TenantAdmin | /sla/calendar | P2-05 |
| 5 | Configure Holidays | TenantAdmin | /sla/holidays | P2-05 |
| 6 | Simulate SLA | TenantAdmin | /sla/simulation | P2-08 |

```mermaid
%% Diagram: J5-A SLA Policy Configuration | Journey: J5 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Create/Edit\nSLA Policy"]
        UC2["Configure\nPolicy Matrix"]
        UC3["Configure Escalation\nThresholds"]
        UC4["Configure\nBusiness Hours"]
        UC5["Configure\nHolidays"]
        UC6["Simulate SLA"]
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC5
    TA --> UC6
```

---

## J5-B: SLA Monitoring & System Processes

### Description

Covers SLA monitoring views and the automated system processes that drive the SLA engine. Agent and TeamLead view SLA timers across active tickets. TeamLead monitors SLA breaches and escalation history. TenantAdmin and TeamLead access the compliance dashboard showing per-tenant SLA compliance percentage, trend charts, and breach logs. Agent and EndUser see the SLA countdown on individual tickets. On the system side, when an incident is created, the SLA timer starts by resolving the applicable SLA policy from the policy matrix. The BullMQ-based monitor continuously checks elapsed time, pausing the timer outside business hours (factoring in the factory calendar fetched from SAP). When a breach is detected, the system triggers escalation, creates an email job, and sends the breach notification via SMTP.

### Actors

- **Agent** — views SLA timers, views SLA on ticket
- **TeamLead** — views SLA timers, views breaches, views escalation history, views compliance dashboard
- **TenantAdmin** — views compliance dashboard
- **EndUser** — views SLA on own ticket
- **System** (inside boundary) — starts timer, resolves policy, monitors, pauses outside business hours, detects breach, triggers escalation, creates email job, sends notification, fetches factory calendar
- **External: SAP System** — source of factory calendar data

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View SLA Timers | Agent, TeamLead | /sla/timers | P1-05 |
| 2 | View SLA Breaches | TeamLead | /sla/breaches | P1-05, P2-08 |
| 3 | View Escalation History | TeamLead | /sla/escalations | P1-05 |
| 4 | View Compliance Dashboard | TenantAdmin, TeamLead | /sla/compliance-dashboard | P2-08 |
| 5 | View SLA on Ticket | Agent, EndUser | /incidents/:id/sla | P1-05 |
| 6 | Start SLA Timer | System | — | P1-05 |
| 7 | Resolve SLA Policy | System | — | P2-08 |
| 8 | Monitor SLA Timer | System | — | P1-05 |
| 9 | Pause Timer (Outside Business Hours) | System | — | P2-05 |
| 10 | Detect SLA Breach | System | — | P1-05 |
| 11 | Trigger Escalation | System | — | P1-05 |
| 12 | Create Email Job | System | — | P1-10 |
| 13 | Send Breach Notification | System | — | P1-10 |
| 14 | Fetch Factory Calendar | System | — | P2-05 |

```mermaid
%% Diagram: J5-B SLA Monitoring & System Processes | Journey: J5 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    TL(["TeamLead"])
    TA(["TenantAdmin"])
    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Monitoring ["SLA Monitoring"]
            UC1["View\nSLA Timers"]
            UC2["View\nSLA Breaches"]
            UC3["View Escalation\nHistory"]
            UC4["View Compliance\nDashboard"]
            UC5["View SLA\non Ticket"]
        end
        subgraph Engine ["SLA Engine"]
            UC6["Start\nSLA Timer"]
            UC7["Resolve\nSLA Policy"]
            UC8["Monitor\nSLA Timer"]
        end
    end

    ExtSAP{{"SAP System"}}

    AG --> UC1
    AG --> UC5
    TL --> UC1
    TL --> UC2
    TL --> UC3
    TL --> UC4
    TA --> UC4
    EU --> UC5

    UC6 -->|"«include»"| UC7
    UC8 -->|"«extend»"| UC6
```

> **System process chain (not all shown in diagram for readability):** Monitor SLA Timer → «extend» Pause Timer (outside business hours) → «extend» Detect SLA Breach → «include» Trigger Escalation → «include» Create Email Job → «include» Send Breach Notification. Fetch Factory Calendar supplies business hours data from SAP System via DestinationService, cached in Redis.

---

## J5 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J5-A: SLA Policy Configuration | 6 | TenantAdmin |
| J5-B: SLA Monitoring & System Processes | 14 | Agent, TeamLead, TenantAdmin, EndUser, System |
| **Total** | **20** | |
