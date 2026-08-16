---
diagram: Billing & Data Privacy
journey: J2
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 8
split: 2 of 2
continues_from: J2a-er-rbac-tenant-lifecycle.md
---

## Description

This diagram covers the billing engine and data-privacy lifecycle within the Platform Core domain. It is split from J2a (RBAC & Tenant Lifecycle) to keep the bounded contexts within the ten-entity limit.

**BillingPlan** defines the commercial agreement per tenant: the plan name, price per unit, and billing cycle (Monthly or Annual). Each plan may have one or more **OverageThreshold** records that trigger alerts when usage exceeds defined unit limits. **UsageEvent** records metered events (ActiveUser, TicketCreated, SAPSystemConnected) with a quantity and timestamp. At billing cycle close, events are aggregated into an **Invoice** which carries a Stripe reference, a billing period, a total amount, and a lifecycle status (Draft → Issued → Paid or Failed).

The data-privacy side is built around **DataCategory**, which classifies data as PII, Sensitive, or General. Each category has a **RetentionSchedule** that specifies the number of days data may be retained and the governing regulation. Schedules drive **PurgeJob** execution — a background process that runs on a schedule, tracks the last run timestamp, and reports the number of records purged. PurgeJobs link to a specific RetentionSchedule (not directly to a DataCategory), ensuring that changes to retention policy propagate correctly.

**Entities (8):** Tenant, BillingPlan, UsageEvent, Invoice, OverageThreshold, DataCategory, RetentionSchedule, PurgeJob.

**Continues from:** `J2a-er-rbac-tenant-lifecycle.md` (RBAC and tenant lifecycle entities).

```mermaid
%% Continues from: J2a RBAC & Tenant Lifecycle
%% Diagram: J2b Billing & Data Privacy | Journey: J2 | Version: 3
erDiagram
    Tenant {
        UUID id PK
        VARCHAR name
        ENUM path "P1 P2 Local"
        ENUM status "Active Suspended Deleted"
    }
    BillingPlan {
        UUID id PK
        UUID tenant_id FK
        VARCHAR plan_name
        DECIMAL price_per_unit
        ENUM billing_cycle "Monthly Annual"
    }
    UsageEvent {
        UUID id PK
        UUID tenant_id FK
        ENUM event_type "ActiveUser TicketCreated SAPSystemConnected"
        INTEGER quantity
        TIMESTAMP recorded_at
    }
    Invoice {
        UUID id PK
        UUID tenant_id FK
        VARCHAR stripe_invoice_id
        DATE period_start
        DATE period_end
        DECIMAL total_amount
        ENUM status "Draft Issued Paid Failed"
    }
    OverageThreshold {
        UUID id PK
        UUID billing_plan_id FK
        INTEGER threshold_units
        BOOLEAN alert_sent
    }
    DataCategory {
        UUID id PK
        VARCHAR name
        TEXT description
        ENUM classification "PII Sensitive General"
    }
    RetentionSchedule {
        UUID id PK
        UUID tenant_id FK
        UUID category_id FK
        INTEGER retention_days
        VARCHAR regulation
    }
    PurgeJob {
        UUID id PK
        UUID tenant_id FK
        UUID schedule_id FK
        TIMESTAMP last_run
        INTEGER records_purged
        ENUM status "Pending Running Complete Failed"
    }

    Tenant ||--o{ BillingPlan : "subscribes"
    Tenant ||--o{ UsageEvent : "generates"
    Tenant ||--o{ Invoice : "billed"
    BillingPlan ||--o{ OverageThreshold : "limits"
    DataCategory ||--o{ RetentionSchedule : "defines"
    RetentionSchedule ||--o{ PurgeJob : "triggers"
```
