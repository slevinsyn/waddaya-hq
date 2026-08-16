---
diagram: Configuration Management Database
journey: J-Cross
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 3
---

## Description

The CMDB is a cross-cutting domain that provides configuration item (CI) data to multiple journeys. Tickets (J3), problem records (J3), and change records (J6) all reference CIs via their `ci_id` foreign keys. The CMDB also links to SAP destinations (J4) for system connectivity and to SLA policies (J5) for service-level differentiation by business criticality.

**SAPSystem** represents a discovered or manually registered SAP system. It stores the SID, client, landscape tier (Production, QA, or Development), host, system type (S/4HANA, ECC, BW, SolMan, or Other), version, kernel patch level, an optional owner (User), a status (Active or Decommissioned), an optional link to a J4 SAPDestination, and a last-discovered timestamp.

**BusinessService** represents a logical service that may span multiple SAP and non-SAP systems. Each service has a name, description, a criticality rating (Critical, High, Medium, Low), an optional owning team (cross-ref to J3 Team), and an optional SLA policy reference (cross-ref to J5 SLAPolicy).

**CIRelationship** models the graph of dependencies between configuration items. It uses a polymorphic parent/child pattern: both `parent_ci_type` and `child_ci_type` are ENUMs of (SAPSystem, BusinessService), with corresponding UUID fields. The `relationship_type` captures the nature of the dependency: runs_on, depends_on, feeds_into, or transport_path.

**Entities (3):** SAPSystem, BusinessService, CIRelationship.

**Cross-journey references:**
- Ticket.ci_id → SAPSystem / BusinessService (J3 → CMDB) — affected configuration item
- ProblemRecord.ci_id → SAPSystem / BusinessService (J3 → CMDB) — affected configuration item
- ChangeRecord.ci_id → SAPSystem / BusinessService (J6 → CMDB) — changed configuration item
- SAPSystem.destination_id → SAPDestination (CMDB → J4) — RFC/HTTP connectivity
- SAPSystem.owner → User (CMDB → J1) — system ownership
- BusinessService.owning_team → Team (CMDB → J3) — service ownership
- BusinessService.sla_policy_ref → SLAPolicy (CMDB → J5) — service-level governance

```mermaid
%% Diagram: CMDB Configuration Management Database | Journey: Cross-Cutting | Version: 3
erDiagram
    SAPSystem {
        UUID id PK
        UUID tenant_id FK
        VARCHAR sid "3-char SAP SID"
        VARCHAR client "3-char"
        ENUM landscape_tier "Production QA Development"
        VARCHAR host
        ENUM system_type "S4HANA ECC BW SolMan Other"
        VARCHAR version
        VARCHAR kernel_patch_level
        UUID owner FK "Cross-ref User"
        ENUM status "Active Decommissioned"
        UUID destination_id FK "Cross-ref J4 SAPDestination"
        TIMESTAMP last_discovered_at
    }
    BusinessService {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        TEXT description
        ENUM criticality "Critical High Medium Low"
        UUID owning_team FK "Cross-ref J3 Team"
        UUID sla_policy_ref FK "Cross-ref J5 SLAPolicy"
    }
    CIRelationship {
        UUID id PK
        UUID tenant_id FK
        ENUM parent_ci_type "SAPSystem BusinessService"
        UUID parent_ci_id
        ENUM child_ci_type "SAPSystem BusinessService"
        UUID child_ci_id
        ENUM relationship_type "runs_on depends_on feeds_into transport_path"
    }

    SAPSystem }o--o| SAPDestination : "connected via"
    BusinessService }o--o| Team : "owned by"
    BusinessService }o--o| SLAPolicy : "governed by"
```
