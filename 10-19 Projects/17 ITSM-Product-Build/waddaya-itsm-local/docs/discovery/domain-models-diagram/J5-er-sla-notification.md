---
diagram: SLA & Notification Domain
journey: J5
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 9
---

## Description

The SLA & Notification domain enforces service-level agreements and manages all outbound notifications. It bridges the Incident domain (J3) with the SAP business calendar to calculate elapsed business hours accurately.

**SLAPolicy** is the top-level SLA definition per tenant. Each policy has a name, response and resolution target hours, a reference to a **FactoryCalendar** (which determines business hours), and an active toggle. **SLAPolicyMatrix** maps priority levels and service categories to specific SLA policies, enabling differentiated SLAs (e.g., P1 incidents on SAP Basis get a tighter SLA than P3 incidents on general IT). **EscalationThreshold** defines percentage-based escalation triggers on a policy: at what percentage of elapsed target time to send an email warning, auto-escalate, or reassign.

**SLATimer** is the runtime entity that tracks wall-clock and business-hour elapsed time for a specific ticket. It records start, pause, resume, and stop timestamps, computes elapsed business hours, and raises a `breach_flag` when targets are exceeded. The `business_hours_only` flag determines whether the timer pauses outside working hours. When a breach occurs, a **BreachFlag** record is created specifying the breach type (Response or Resolution), the exact breach timestamp, and whether an escalation was triggered.

**FactoryCalendar** caches SAP factory calendar data per tenant, country, and year, including public holiday arrays. **BusinessHours** defines the working hours per day-of-week for a given calendar, including timezone. SLA timers pause outside these windows when `business_hours_only` is true.

**NotificationTemplate** stores email and in-app notification templates with variable placeholders. **EmailJob** is the queue entity for outbound email: it references a template, carries the recipient, subject, a JSON payload for variable substitution, a status lifecycle (Pending → Sent or Failed → Retrying), a retry counter, and queued/sent timestamps.

**Entities (9):** SLAPolicy, SLAPolicyMatrix, EscalationThreshold, SLATimer, BreachFlag, FactoryCalendar, BusinessHours, NotificationTemplate, EmailJob.

**Cross-journey references:**
- SLATimer.ticket_id → Ticket (J3) — SLA tracking per incident
- SLAPolicy is consumed by BusinessService.sla_policy_ref (CMDB) — service-level governance
- SLAPolicy is consumed by ServiceItem.sla_policy_ref (J7) — request SLA governance
- SLAPolicy is consumed by FulfillmentWorkflow.sla_policy_ref (J7) — workflow SLA
- BreachFlag escalation triggers feed into EscalationRule (J3)

```mermaid
%% Diagram: J5 SLA & Notification Domain | Journey: J5 | Version: 3
erDiagram
    SLAPolicy {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        TEXT description
        FLOAT response_target_hrs
        FLOAT resolution_target_hrs
        UUID calendar_ref FK
        BOOLEAN active
    }
    SLAPolicyMatrix {
        UUID id PK
        UUID tenant_id FK
        ENUM priority "P1 P2 P3 P4"
        VARCHAR service_category
        UUID policy_id FK
    }
    EscalationThreshold {
        UUID id PK
        UUID policy_id FK
        INTEGER threshold_pct
        ENUM action "EmailWarning AutoEscalate Reassign"
        VARCHAR notify_role
    }
    SLATimer {
        UUID id PK
        UUID ticket_id FK
        UUID policy_id FK
        TIMESTAMP started_at
        TIMESTAMP paused_at
        TIMESTAMP resumed_at
        TIMESTAMP stopped_at
        FLOAT elapsed_business_hours
        BOOLEAN breach_flag
        BOOLEAN business_hours_only
    }
    BreachFlag {
        UUID id PK
        UUID timer_id FK
        ENUM breach_type "Response Resolution"
        TIMESTAMP breached_at
        BOOLEAN escalation_triggered
    }
    FactoryCalendar {
        UUID id PK
        UUID tenant_id FK
        VARCHAR calendar_id "SAP factory cal ID"
        VARCHAR country_code
        INTEGER year
        DATE_ARRAY public_holidays
        TIMESTAMP cached_at
    }
    BusinessHours {
        UUID id PK
        UUID calendar_id FK
        ENUM day_of_week "Mon Tue Wed Thu Fri Sat Sun"
        TIME start_time
        TIME end_time
        VARCHAR timezone
    }
    NotificationTemplate {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        ENUM channel "Email InApp"
        TEXT body_template
        TEXT_ARRAY variables
    }
    EmailJob {
        UUID id PK
        UUID tenant_id FK
        UUID template_id FK
        VARCHAR recipient
        VARCHAR subject
        JSONB payload
        ENUM status "Pending Sent Failed Retrying"
        INTEGER retry_count
        TIMESTAMP queued_at
        TIMESTAMP sent_at
    }

    Ticket ||--o| SLATimer : "tracked"
    SLATimer }o--o| SLAPolicy : "governed by"
    SLATimer ||--o{ BreachFlag : "creates"
    SLAPolicy ||--o{ SLAPolicyMatrix : "defines"
    SLAPolicy ||--o{ EscalationThreshold : "triggers"
    SLAPolicy }o--|| FactoryCalendar : "uses calendar"
    FactoryCalendar ||--o{ BusinessHours : "defines hours"
    NotificationTemplate ||--o{ EmailJob : "used by"
```
