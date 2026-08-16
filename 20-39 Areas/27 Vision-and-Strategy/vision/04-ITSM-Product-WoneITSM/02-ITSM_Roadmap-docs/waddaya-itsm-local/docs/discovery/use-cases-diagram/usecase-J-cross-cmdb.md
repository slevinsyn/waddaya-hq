---
document: Wone-ITSM — J-Cross CMDB Use Case Diagrams
journey: J-Cross
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-12, P2-09
---

# J-Cross — CMDB (Configuration Management Database)

> **Canonical roles used:** TenantAdmin, Admin, Agent, System
> **External systems:** SAP System (source of auto-discovery metadata)
> **Related journeys:** J3-C (Link to Affected CI on incidents), J3-Problem (Link to Affected CI on problems), J6-B (Link to Affected CI on changes), J4-A (DestinationService powers auto-discovery RFC calls)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## CMDB-A: CI Lifecycle & Management

### Description

Covers the Configuration Management Database that underpins incident, problem, and change management across J3, J4, and J6. TenantAdmin, Admin, and Agent view the CI (Configuration Item) list — two CI types are supported: SAPSystem (representing connected SAP instances with metadata like system ID, client, landscape tier) and BusinessService (representing logical services composed of one or more SAPSystem CIs). TenantAdmin views CI types, CI details, CI dependency graphs (CIRelationship records showing which BusinessServices depend on which SAPSystems), CI history, CI audit log, and manages relationships between CIs. Agent views CI details and looks up linked tickets (reverse lookup: from a CI, find all incidents, changes, and problems that reference it).

### Actors

- **TenantAdmin** — views CI list/types/details/dependencies/history/audit, manages relationships
- **Admin** — views CI list/details/dependencies
- **Agent** — views CI list/details, views CI linked tickets

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View CI List | TenantAdmin, Admin, Agent | /cmdb/ci-list | P2-09 |
| 2 | View CI Types | TenantAdmin | /cmdb/ci-types | P2-09 |
| 3 | View CI Details | TenantAdmin, Admin, Agent | /cmdb/:ciId/details | P2-09 |
| 4 | View CI Dependencies | TenantAdmin, Admin | /cmdb/:ciId/dependencies | P2-09 |
| 5 | View CI Linked Tickets | Agent | /cmdb/:ciId/linked-tickets | P2-09 |
| 6 | View CI History | TenantAdmin | /cmdb/:ciId/history | P2-09 |
| 7 | View CI Audit Log | TenantAdmin | /cmdb/:ciId/audit-log | P2-09, P1-12 |
| 8 | Manage Relationships | TenantAdmin | /cmdb/relationships | P2-09 |

```mermaid
%% Diagram: J-Cross CMDB CI Lifecycle | Journey: J-Cross | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])
    AD(["Admin"])
    AG(["Agent"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["View CI List"]
        UC2["View CI Types"]
        UC3["View CI Details"]
        UC4["View CI\nDependencies"]
        UC5["View CI\nLinked Tickets"]
        UC6["View CI History"]
        UC7["View CI\nAudit Log"]
        UC8["Manage\nRelationships"]
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC6
    TA --> UC7
    TA --> UC8
    AD --> UC1
    AD --> UC3
    AD --> UC4
    AG --> UC1
    AG --> UC3
    AG --> UC5
```

---

## CMDB-B: Service Mapping & Auto-Discovery

### Description

Covers the service mapping visualisation and automated CI discovery from SAP systems. TenantAdmin and Admin access the service mapping view showing the full BusinessService → SAPSystem dependency graph — this powers impact analysis when an incident affects a specific SAP system. TenantAdmin triggers auto-discovery, which dispatches a BullMQ job to read SAP system metadata via RFC through DestinationService (J4-A), automatically creating or updating SAPSystem CIs with current metadata (system ID, client number, kernel release, database type, installed components).

### Actors

- **TenantAdmin** — views service mapping, triggers auto-discovery
- **Admin** — views service mapping
- **System** (inside boundary) — executes auto-discovery, stores discovered CIs
- **External: SAP System** — source of auto-discovery metadata

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View Service Mapping | TenantAdmin, Admin | /cmdb/service-mapping | P2-09 |
| 2 | Trigger Auto-Discovery | TenantAdmin | /cmdb/auto-discovery | P2-09 |
| 3 | Execute Auto-Discovery | System | — | P2-09 |
| 4 | Store Discovered CIs | System | — | P2-09 |

```mermaid
%% Diagram: J-Cross CMDB Service Mapping & Auto-Discovery | Journey: J-Cross | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])
    AD(["Admin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["View Service\nMapping"]
        UC2["Trigger\nAuto-Discovery"]
        UC3["Execute\nAuto-Discovery"]
        UC4["Store\nDiscovered CIs"]
    end

    ExtSAP{{"SAP System"}}

    TA --> UC1
    TA --> UC2
    AD --> UC1

    UC2 -->|"«include»"| UC3
    UC3 -->|"«include»"| UC4
    UC3 --> ExtSAP
```

---

## J-Cross Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| CMDB-A: CI Lifecycle & Management | 8 | TenantAdmin, Admin, Agent |
| CMDB-B: Service Mapping & Auto-Discovery | 4 | TenantAdmin, Admin, System |
| **Total** | **12** | |
