---
diagram: Change Management Domain
journey: J6
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 7
---

## Description

The Change Management domain governs the lifecycle of planned changes to the SAP and ITSM landscape, from submission through CAB review, implementation, rollback planning, post-implementation review, and transport request tracking.

**ChangeRecord** is the central entity. Each record carries a title, description, a status lifecycle (Submitted → Approved/Rejected → Implementing → Closed), a change type (Normal, Emergency, or Standard), a risk rating, the requesting and reviewing users, an optional CMDB CI reference, an implementation window expressed as a PostgreSQL timestamp range, and a creation timestamp.

**CABGate** models the Change Advisory Board review. Each change may have at most one CAB review, recording the scheduled review date, the outcome (Approved or Rejected), reviewer notes, an optional rejection reason, and completion timestamp.

**ImplementationTask** breaks a change into executable work items. Each task has a description, status (Pending → InProgress → Done/Failed), an assigned user, and a completion timestamp. **RollbackPlan** documents the reversal procedure: the step-by-step instructions, whether a SAP transport reversal is required, whether the rollback was activated, and when.

**PIR** (Post-Implementation Review) captures the outcome (Success, Failure, or PartialSuccess), lessons learned, who completed the review, and when. **TransportRequest** tracks SAP transport objects associated with a change: the TR number, its lifecycle status (Created → Released → Imported/Failed), the current system it resides on, a link to the **SAPLandscapePath** defining the transport route (e.g., DEV → QAS → PRD), and a last-synced timestamp.

**SAPLandscapePath** defines an ordered sequence of SAP systems through which transports flow, with references to the J4 SAPDestination entities for each step.

**Entities (7):** ChangeRecord, CABGate, ImplementationTask, RollbackPlan, PIR, TransportRequest, SAPLandscapePath.

**Cross-journey references:**
- ChangeRecord.ci_id → SAPSystem / BusinessService (CMDB) — changed configuration item
- ChangeRecord.requested_by, ChangeRecord.reviewed_by → User (J1) — actor references
- ImplementationTask.assigned_to → User (J1) — task assignment
- TransportRequest.landscape_path_id → SAPLandscapePath (internal) — transport route
- SAPLandscapePath.destination_refs → SAPDestination (J4) — system connectivity

```mermaid
%% Diagram: J6 Change Management Domain | Journey: J6 | Version: 3
erDiagram
    ChangeRecord {
        UUID id PK
        UUID tenant_id FK
        VARCHAR title
        TEXT description
        ENUM status "Submitted Approved Rejected Implementing Closed"
        ENUM change_type "Normal Emergency Standard"
        ENUM risk_rating "Low Medium High"
        UUID requested_by FK
        UUID reviewed_by FK
        UUID ci_id FK "Cross-ref CMDB"
        TSTZRANGE implementation_window
        TIMESTAMP created_at
    }
    CABGate {
        UUID id PK
        UUID change_id FK
        TIMESTAMP scheduled_at
        ENUM outcome "Approved Rejected"
        TEXT cab_notes
        TEXT rejection_reason
        TIMESTAMP completed_at
    }
    ImplementationTask {
        UUID id PK
        UUID change_id FK
        TEXT task_description
        ENUM status "Pending InProgress Done Failed"
        UUID assigned_to FK
        TIMESTAMP completed_at
    }
    RollbackPlan {
        UUID id PK
        UUID change_id FK
        TEXT steps
        BOOLEAN tr_reverse_required
        BOOLEAN activated
        TIMESTAMP activated_at
    }
    PIR {
        UUID id PK
        UUID change_id FK
        ENUM outcome "Success Failure PartialSuccess"
        TEXT lessons_learned
        UUID completed_by FK
        TIMESTAMP completed_at
    }
    TransportRequest {
        UUID id PK
        UUID tenant_id FK
        VARCHAR tr_number
        UUID change_id FK
        ENUM status "Created Released Imported Failed"
        VARCHAR current_system
        UUID landscape_path_id FK
        TIMESTAMP last_synced_at
    }
    SAPLandscapePath {
        UUID id PK
        UUID tenant_id FK
        VARCHAR path_name
        TEXT_ARRAY steps "e.g. DEV QAS PRD"
        UUID_ARRAY destination_refs "J4 SAPDestination IDs"
    }

    ChangeRecord ||--o| CABGate : "reviewed"
    ChangeRecord ||--o{ ImplementationTask : "tasks"
    ChangeRecord ||--o| RollbackPlan : "fallback"
    ChangeRecord ||--o| PIR : "evaluation"
    ChangeRecord ||--o{ TransportRequest : "linked"
    TransportRequest }o--|| SAPLandscapePath : "follows path"
```
