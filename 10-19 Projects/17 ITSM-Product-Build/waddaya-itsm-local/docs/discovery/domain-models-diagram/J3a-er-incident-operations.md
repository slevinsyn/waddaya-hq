---
diagram: Incident Operations
journey: J3
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 9
split: 1 of 2
continuation: J3b-er-problem-management.md
---

## Description

The Incident Operations diagram models the core ticket lifecycle and the organisational structures that support incident resolution. It is split from J3b (Problem Management) to keep within the entity limit.

**Ticket** is the central entity. Every incident begins as a ticket with a status lifecycle of New → InProgress → Pending → Resolved → Closed. Priority is calculated from a urgency × impact matrix and expressed as P1 through P4. Tickets carry a title, description, category/subcategory classification, and a reference to the user who created them. The `ci_id` field is a cross-domain foreign key pointing to a CMDB configuration item (SAPSystem or BusinessService). An optional `sla_timer_id` links the ticket to the J5 SLA domain.

**Comment** stores threaded discussion on a ticket. The `internal` flag distinguishes technician-only notes from customer-visible replies. **ChangeLog** is an immutable audit trail of field-level changes on a ticket — who changed what, from which value to which, and when.

**ResolverGroup** is the assignment target for tickets. Groups belong to a **Team**, which in turn belongs to a **Department**. The `escalation_lead` on a resolver group identifies the person notified when SLA thresholds are approached. **EscalationRule** defines automatic escalation triggers: SLA breach, priority level, or manual override, specifying which resolver group receives the escalated ticket and the notification channel.

**Priority** is a reference lookup that maps P1–P4 levels to response and resolution target hours. **ClassificationResult** stores the output of the AI classification engine: a suggested category, priority, resolver group, a confidence score, the model version used, and an optional agent feedback flag (Accepted or Rejected) for reinforcement learning.

**Entities (9):** Ticket, Comment, ChangeLog, ResolverGroup, Team, Department, Priority, EscalationRule, ClassificationResult.

**Split note:** Problem management entities continue in `J3b-er-problem-management.md`.

**Cross-journey references:**
- Ticket.ci_id → SAPSystem / BusinessService (CMDB) — affected configuration item
- Ticket.sla_timer_id → SLATimer (J5) — SLA tracking
- Ticket.created_by, Ticket.assigned_to → User (J1) — actor references
- Team is consumed by BusinessService.owning_team (CMDB) and ResolverGroup linkage
- ClassificationResult feedback feeds into J8 FeedbackRecord

```mermaid
%% Diagram: J3a Incident Operations | Journey: J3 | Version: 3
erDiagram
    Ticket {
        UUID id PK
        UUID tenant_id FK
        VARCHAR title
        TEXT description
        ENUM status "New InProgress Pending Resolved Closed"
        ENUM urgency "High Medium Low"
        ENUM impact "High Medium Low"
        ENUM priority "P1 P2 P3 P4"
        VARCHAR category
        VARCHAR subcategory
        UUID created_by FK
        UUID assigned_group FK
        UUID assigned_to FK
        UUID ci_id FK "Cross-ref CMDB"
        TEXT resolution_notes
        TIMESTAMP created_at
        TIMESTAMP resolved_at
        TIMESTAMP closed_at
        UUID sla_timer_id FK "Cross-ref J5"
    }
    Comment {
        UUID id PK
        UUID ticket_id FK
        UUID tenant_id FK
        UUID author_id FK
        TEXT body
        BOOLEAN internal
        TIMESTAMP created_at
    }
    ChangeLog {
        UUID id PK
        UUID ticket_id FK
        UUID tenant_id FK
        VARCHAR field_name
        TEXT old_value
        TEXT new_value
        UUID changed_by FK
        TIMESTAMP changed_at
    }
    ResolverGroup {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        UUID team_id FK
        UUID escalation_lead FK
    }
    Team {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        UUID department_id FK
        UUID lead_id FK
    }
    Department {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
    }
    Priority {
        UUID id PK
        ENUM level "P1 P2 P3 P4"
        INTEGER response_target_hrs
        INTEGER resolution_target_hrs
    }
    EscalationRule {
        UUID id PK
        UUID tenant_id FK
        ENUM trigger "SLABreach Priority Manual"
        UUID escalate_to_group FK
        ENUM notify_channel "Email InApp"
    }
    ClassificationResult {
        UUID id PK
        UUID ticket_id FK
        VARCHAR suggested_category
        ENUM suggested_priority "P1 P2 P3 P4"
        UUID suggested_group FK
        FLOAT confidence
        ENUM feedback "Accepted Rejected"
        VARCHAR model_version
    }

    Ticket ||--o{ Comment : "has"
    Ticket ||--o{ ChangeLog : "tracks"
    Ticket }o--|| ResolverGroup : "assigned"
    Ticket ||--o| ClassificationResult : "classified"
    ResolverGroup }o--o| Team : "belongs"
    Team }o--|| Department : "part of"
    EscalationRule }o--|| ResolverGroup : "escalates to"
```
