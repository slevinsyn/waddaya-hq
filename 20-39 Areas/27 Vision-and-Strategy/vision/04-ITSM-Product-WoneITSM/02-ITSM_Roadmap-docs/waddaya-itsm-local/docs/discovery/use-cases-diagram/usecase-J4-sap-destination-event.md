---
document: Wone-ITSM — J4 SAP Destination & Event Management Use Case Diagrams
journey: J4
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-04, P1-08, P1-12, ADR-002
---

# J4 — SAP Destination Service & Event Management

> **Canonical roles used:** TenantAdmin, Admin, Agent, TeamLead, System
> **External systems:** SAP System
> **Related journeys:** J3 (auto-created incidents from event threshold breach), J6 (TR movement uses DestinationService), J-Cross (auto-discovery uses DestinationService)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J4-A: Destination Configuration & Testing

### Description

Covers the configuration and testing of SAP connectivity through the path-agnostic DestinationService interface. On Path 1 (BTP), this maps to the BTP Destination Service; on Path 2 (self-hosted), it maps to the self-managed `sap_destinations` table per ADR-002. TenantAdmin and Admin create destination records specifying the target SAP system URL, client, system number, and authentication method (Basic Auth, OAuth 2.0 client credentials, X.509 certificate, or Principal Propagation). They test the connection to verify connectivity before the destination goes live. When the ITSM application needs to call SAP (RFC or HTTP), the system resolves the destination at runtime, logs and monitors the call, and stores the configuration. All outbound calls to customer SAP systems route exclusively through DestinationService — zero hardcoded credentials.

### Actors

- **TenantAdmin** — creates destinations, configures authentication, tests connections
- **Admin** — creates destinations for department SAP systems, tests connections
- **System** (inside boundary) — invokes RFC calls, resolves destinations, logs and monitors, stores config
- **External: SAP System** — target of RFC/HTTP calls

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create Destination | TenantAdmin, Admin | /sap-events/destinations | P1-04 |
| 2 | Configure Authentication | TenantAdmin | /sap-events/destinations | P1-04 |
| 3 | Test Connection | TenantAdmin, Admin | /sap-events/connection-tests | P1-04 |
| 4 | Invoke RFC Call | System | — | P1-04, P1-08 |
| 5 | Resolve Destination | System | — | P1-04 |
| 6 | Log & Monitor Call | System | — | P1-04 |
| 7 | Store Destination Config | System | — | P1-04 |

```mermaid
%% Diagram: J4-A Destination Configuration & Testing | Journey: J4 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])
    AD(["Admin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Create\nDestination"]
        UC2["Configure\nAuthentication"]
        UC3["Test\nConnection"]
        UC4["Invoke\nRFC Call"]
        UC5["Resolve\nDestination"]
        UC6["Log &\nMonitor Call"]
        UC7["Store Destination\nConfig"]
    end

    ExtSAP{{"SAP System"}}

    TA --> UC1
    TA --> UC2
    TA --> UC3
    AD --> UC1
    AD --> UC3

    UC4 -->|"«include»"| UC5
    UC4 -->|"«include»"| UC6
    UC1 -->|"«include»"| UC7
    UC4 --> ExtSAP
    UC3 --> ExtSAP
```

---

## J4-B: Event Dashboard & Configuration

### Description

Covers the agent-facing event dashboard and TenantAdmin configuration of the event pipeline. Agent and TeamLead view the event dashboard showing real-time and historical SAP system events. Agent drills into event lists, event details, event classification reasoning, and linked incidents (auto-created when thresholds are breached). TenantAdmin configures suppression rules (four rule types: Pattern, TCode, Client, CountInWindow), event thresholds (warning → exception auto-escalation), and severity mapping (default severity by landscape tier: Production = Exception, QA = Warning, Dev = Info).

### Actors

- **Agent** — views event dashboard, list, details, classification, linked incidents, reviews auto-created incidents, views history and audit log
- **TeamLead** — views event dashboard, monitors escalations
- **TenantAdmin** — configures suppression rules, event thresholds, severity mapping

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View Event Dashboard | Agent, TeamLead | /sap-events/dashboard | P1-08 |
| 2 | View Event List | Agent | /sap-events/events | P1-08 |
| 3 | View Event Details | Agent | /sap-events/:eventId/details | P1-08 |
| 4 | View Event Classification | Agent | /sap-events/:eventId/classification | P1-08 |
| 5 | View Linked Incident | Agent | /sap-events/:eventId/linked-incident | P1-08 |
| 6 | Review Auto-Created Incident | Agent | /sap-events/:eventId/linked-incident | P1-08 |
| 7 | Configure Suppression Rules | TenantAdmin | /sap-events/suppression-rules | P1-08 |
| 8 | Configure Event Thresholds | TenantAdmin | /sap-events/thresholds | P1-08 |
| 9 | Configure Severity Mapping | TenantAdmin | /sap-events/severity-mapping | P1-08 |
| 10 | View Event History | Agent | /sap-events/:eventId/history | P1-08 |
| 11 | View Event Audit Log | Agent, TenantAdmin | /sap-events/:eventId/audit-log | P1-12 |

```mermaid
%% Diagram: J4-B Event Dashboard & Configuration | Journey: J4 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    TL(["TeamLead"])
    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Dashboard ["Event Dashboard"]
            UC1["View Event\nDashboard"]
            UC2["View\nEvent List"]
            UC3["View\nEvent Details"]
            UC4["View Event\nClassification"]
        end
        UC5["View Linked\nIncident"]
        UC6["Review Auto-Created\nIncident"]
        UC7["Configure\nSuppression Rules"]
        UC8["Configure Event\nThresholds"]
    end

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC5
    AG --> UC6
    TL --> UC1
    TA --> UC7
    TA --> UC8
```

---

## J4-C: Event Pipeline System Processes

### Description

Covers the automated system processes that power the SAP event pipeline. The system polls SM21 logs and ST22 dumps from connected SAP systems via DestinationService on a BullMQ schedule. Each raw event is classified by severity based on configurable severity mapping rules tied to the landscape tier. Suppression rules are applied to filter noise. Events that pass suppression are checked against thresholds — if the threshold is breached, the system auto-creates an incident (linking back to J3 Incident Management). Duplicate events are detected using content fingerprinting and marked with a `duplicate_of` reference.

### Actors

- **System** (inside boundary) — polls, classifies, suppresses, checks thresholds, auto-creates incidents, detects duplicates
- **External: SAP System** — source of SM21/ST22 data

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Poll SM21 Logs | System | — | P1-08 |
| 2 | Poll ST22 Dumps | System | — | P1-08 |
| 3 | Classify Event Severity | System | — | P1-08 |
| 4 | Apply Suppression Rules | System | — | P1-08 |
| 5 | Check Event Threshold | System | — | P1-08 |
| 6 | Auto-Create Incident | System | — | P1-08 |
| 7 | Detect Duplicate Event | System | — | P1-08 |

```mermaid
%% Diagram: J4-C Event Pipeline System Processes | Journey: J4 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Poll\nSM21 Logs"]
        UC2["Poll\nST22 Dumps"]
        UC3["Classify Event\nSeverity"]
        UC4["Apply\nSuppression Rules"]
        UC5["Check Event\nThreshold"]
        UC6["Auto-Create\nIncident"]
        UC7["Detect\nDuplicate Event"]
    end

    ExtSAP{{"SAP System"}}

    UC1 --> ExtSAP
    UC2 --> ExtSAP
    UC1 -->|"«include»"| UC3
    UC2 -->|"«include»"| UC3
    UC3 -->|"«include»"| UC4
    UC3 -->|"«extend»"| UC7
    UC4 -->|"«include»"| UC5
    UC5 -->|"«extend»"| UC6
```

---

## J4 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J4-A: Destination Configuration & Testing | 7 | TenantAdmin, Admin, System |
| J4-B: Event Dashboard & Configuration | 11 | Agent, TeamLead, TenantAdmin |
| J4-C: Event Pipeline System Processes | 7 | System |
| **Total** | **25** | |
