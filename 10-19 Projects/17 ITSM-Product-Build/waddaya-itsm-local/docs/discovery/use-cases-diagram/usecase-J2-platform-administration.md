---
document: Wone-ITSM — J2 Platform Administration Use Case Diagrams
journey: J2
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-09, P1-11, P1-12, P1-21, P1-06, P1-10, P2-04, P2-07, P3-01, P3-04, P4-04, ADR-002
---

# J2 — Platform Administration

> **Canonical roles used:** WaddayaPlatformAdmin, TenantAdmin, Admin, System
> **External systems:** SecretService, AuditService
> **Related journeys:** J1 (role assignment starts in onboarding), J3/J6/J7 (workflow execution), J5 (SLA policy config feeds J2-C item SLA)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J2-A: RBAC & Tenant Management

### Description

Covers role-based access control and tenant lifecycle management. TenantAdmin assigns canonical roles to users within their tenant, manages granular permissions, and views the role-permission matrix that maps all six canonical roles to their allowed operations. WaddayaPlatformAdmin handles cross-tenant operations: creating new tenants, viewing tenant details, suspending or reactivating tenants, and managing per-tenant feature flags. TenantAdmin also configures tenant-level settings. The role-permission matrix is the enforcement backbone — every CDS `@restrict` annotation and every INL guard condition traces back to this matrix.

### Actors

- **WaddayaPlatformAdmin** — creates tenants, views details, suspends/reactivates, manages feature flags
- **TenantAdmin** — assigns roles, manages permissions, views role matrix, configures tenant settings
- **Admin** — views role-permission matrix (read-only for their scope)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Assign Role to User | TenantAdmin | /admin/roles-permissions/mapping | P1-09 |
| 2 | Manage Permissions | TenantAdmin | /admin/roles-permissions/permissions | P1-09 |
| 3 | View Role-Permission Matrix | TenantAdmin, Admin | /admin/roles-permissions/role-matrix | P1-09 |
| 4 | View Role Mapping | TenantAdmin | /admin/roles-permissions/mapping | P1-09 |
| 5 | Create Tenant | WaddayaPlatformAdmin | /admin/tenants/create | P2-06 |
| 6 | View Tenant Details | WaddayaPlatformAdmin | /admin/tenants/:tenantId/details | — |
| 7 | Configure Tenant Settings | TenantAdmin | /admin/tenants/:tenantId/config | — |
| 8 | Suspend / Reactivate Tenant | WaddayaPlatformAdmin | /admin/tenants/:tenantId/suspension | P3-02 |

```mermaid
%% Diagram: J2-A RBAC & Tenant Management | Journey: J2 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    WPA(["WaddayaPlatformAdmin"])
    TA(["TenantAdmin"])
    AD(["Admin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Assign Role\nto User"]
        UC2["Manage\nPermissions"]
        UC3["View Role-Permission\nMatrix"]
        UC4["View\nRole Mapping"]
        UC5["Create Tenant"]
        UC6["View\nTenant Details"]
        UC7["Configure\nTenant Settings"]
        UC8["Suspend /\nReactivate Tenant"]
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC7
    AD --> UC3
    WPA --> UC5
    WPA --> UC6
    WPA --> UC8
```

---

## J2-B: Credentials, Audit & Feature Flags

### Description

Covers secrets management, audit logging, and feature flag administration. WaddayaPlatformAdmin views secrets metadata (key name, store type, last rotation timestamp — never the secret values themselves) through the path-agnostic SecretService interface. The system fetches secrets at application startup via SecretService. For audit logging, every user action triggers an automatic system process that captures the action and creates a tamper-proof audit entry via AuditService. TenantAdmin and Admin can view filtered audit logs for their scope. WaddayaPlatformAdmin and TenantAdmin manage per-tenant feature flags that control which capabilities are active.

### Actors

- **WaddayaPlatformAdmin** — views secrets metadata, manages feature flags
- **TenantAdmin** — views audit logs, manages feature flags
- **Admin** — views audit logs (departmental scope)
- **System** (inside boundary) — fetches secrets, captures actions, creates audit entries
- **External: SecretService** — provides secrets
- **External: AuditService** — receives audit events

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View Secrets Metadata | WaddayaPlatformAdmin | /admin/secrets | P1-11, ADR-002 |
| 2 | Fetch Secrets at Startup | System | — | P1-11 |
| 3 | View Audit Logs | TenantAdmin, Admin | /admin/audit-logs | P1-12 |
| 4 | Capture User Action | System | — | P1-12 |
| 5 | Create Audit Entry | System | — | P1-12 |
| 6 | Manage Feature Flags | WaddayaPlatformAdmin, TenantAdmin | /admin/tenants/:tenantId/feature-flags | P2-04, P3-01 |

```mermaid
%% Diagram: J2-B Credentials, Audit & Feature Flags | Journey: J2 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    WPA(["WaddayaPlatformAdmin"])
    TA(["TenantAdmin"])
    AD(["Admin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["View Secrets\nMetadata"]
        UC2["Fetch Secrets\nat Startup"]
        UC3["View\nAudit Logs"]
        UC4["Capture\nUser Action"]
        UC5["Create\nAudit Entry"]
        UC6["Manage\nFeature Flags"]
    end

    ExtSS{{"SecretService"}}
    ExtAS{{"AuditService"}}

    WPA --> UC1
    WPA --> UC6
    TA --> UC3
    TA --> UC6
    AD --> UC3

    UC2 --> ExtSS
    UC4 -->|"«include»"| UC5
    UC5 --> ExtAS
```

---

## J2-C: Workflow & Service Catalog Administration

### Description

Covers the administrative configuration of workflows and the service catalog. TenantAdmin designs workflow state machines — defining states, transitions, guards (role-based or condition-based), and actions (email notification, field update, BullMQ job dispatch). These workflows power incident resolution, change approval, and service request fulfillment across J3, J6, and J7. For the service catalog, TenantAdmin manages service categories and service items, configures dynamic form schemas (JSONB), sets visibility rules, links items to fulfillment workflows, and attaches SLA policies to individual catalog items.

### Actors

- **TenantAdmin** — manages workflows, designs state machines, manages service categories and items, configures item workflows and SLA policies

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Manage Workflows | TenantAdmin | /admin/workflows/list | — |
| 2 | Design Workflow | TenantAdmin | /admin/workflows/:workflowId/designer | — |
| 3 | Manage Service Categories | TenantAdmin | /admin/service-catalog/categories | P1-06 |
| 4 | Manage Service Items | TenantAdmin | /admin/service-catalog/items | P1-06 |
| 5 | Configure Item Workflow | TenantAdmin | /admin/service-catalog/:itemId/workflow-config | P1-06 |
| 6 | Configure Item SLA Policy | TenantAdmin | /admin/service-catalog/:itemId/sla-policy | P1-06, P2-08 |

```mermaid
%% Diagram: J2-C Workflow & Service Catalog Admin | Journey: J2 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Workflows ["Workflow Administration"]
            UC1["Manage\nWorkflows"]
            UC2["Design\nWorkflow"]
        end
        subgraph Catalog ["Service Catalog Administration"]
            UC3["Manage Service\nCategories"]
            UC4["Manage\nService Items"]
            UC5["Configure Item\nWorkflow"]
            UC6["Configure Item\nSLA Policy"]
        end
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC5
    TA --> UC6
```

---

## J2-D: Data Privacy & Notifications

### Description

Covers data privacy compliance (DPDPA 2023 India, Kenya DPA 2019) and notification channel administration. TenantAdmin manages data retention policies that define how long each data category (ticket data, audit logs, personal data) is kept before automatic purging. Consent records track every end user's privacy consent status. Purge history provides an immutable log of all data deletions. Data Subject Access Request (DSAR) processing handles user requests to view or delete their personal data. For notifications, TenantAdmin configures notification channels (email, in-app), manages email templates with variable substitution, and sets up notification rules that define which events trigger which notifications to which recipients.

### Actors

- **TenantAdmin** — manages retention policies, views consent records, views purge history, processes DSARs, configures notification channels, manages email templates, configures notification rules

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Manage Retention Policies | TenantAdmin | /admin/data-privacy/retention-policies | P2-07 |
| 2 | View Consent Records | TenantAdmin | /admin/data-privacy/consent-records | P2-07 |
| 3 | View Purge History | TenantAdmin | /admin/data-privacy/purge-history | P2-07 |
| 4 | Process DSAR Request | TenantAdmin | /admin/data-privacy/dsar-requests | P2-07 |
| 5 | Manage Notification Channels | TenantAdmin | /admin/notifications/channels | P1-10 |
| 6 | Manage Email Templates | TenantAdmin | /admin/notifications/email-templates | P1-10 |
| 7 | Configure Notification Rules | TenantAdmin | /admin/notifications/rules | P1-10 |

```mermaid
%% Diagram: J2-D Data Privacy & Notifications | Journey: J2 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Privacy ["Data Privacy"]
            UC1["Manage Retention\nPolicies"]
            UC2["View Consent\nRecords"]
            UC3["View\nPurge History"]
            UC4["Process\nDSAR Request"]
        end
        subgraph Notif ["Notification Administration"]
            UC5["Manage Notification\nChannels"]
            UC6["Manage Email\nTemplates"]
            UC7["Configure\nNotification Rules"]
        end
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC5
    TA --> UC6
    TA --> UC7
```

---

## J2-E: Billing, User Management & Integrations

### Description

Covers billing visibility, user management, and integration configuration. TenantAdmin views billing plans (subscription tiers), usage events (metered API calls, ticket volumes), and invoices. For user management, TenantAdmin views the user list within their tenant, invites new users via email, and views individual user activity logs. The integrations section allows TenantAdmin to configure the SAP system connection (via DestinationService), email integration (via SMTP destination), webhook endpoints for external event consumption, and API key management for the public REST API (Phase 4).

### Actors

- **TenantAdmin** — views billing, manages users, configures integrations

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | View Billing Plans | TenantAdmin | /admin/billing/plans | P3-04 |
| 2 | View Usage Events | TenantAdmin | /admin/billing/usage-events | P3-04 |
| 3 | View Invoices | TenantAdmin | /admin/billing/invoices | P3-04 |
| 4 | View Users | TenantAdmin | /admin/users/list | — |
| 5 | Invite User | TenantAdmin | /admin/users/invite | — |
| 6 | View User Activity | TenantAdmin | /admin/users/:userId/activity | — |
| 7 | Configure SAP Integration | TenantAdmin | /admin/integrations/sap | P1-04 |
| 8 | Configure Email Integration | TenantAdmin | /admin/integrations/email | P1-10 |
| 9 | Manage Webhooks | TenantAdmin | /admin/integrations/webhooks | — |
| 10 | Manage API Keys | TenantAdmin | /admin/integrations/api-keys | P4-04 |

```mermaid
%% Diagram: J2-E Billing, User Management & Integrations | Journey: J2 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Billing ["Billing"]
            UC1["View\nBilling Plans"]
            UC2["View\nUsage Events"]
            UC3["View Invoices"]
        end
        subgraph Users ["User Management"]
            UC4["View Users"]
            UC5["Invite User"]
            UC6["View\nUser Activity"]
        end
        subgraph Integ ["Integrations"]
            UC7["Configure SAP\nIntegration"]
            UC8["Configure Email\nIntegration"]
        end
    end

    TA --> UC1
    TA --> UC2
    TA --> UC3
    TA --> UC4
    TA --> UC5
    TA --> UC6
    TA --> UC7
    TA --> UC8
```

> **Additional integration use cases:** Manage Webhooks (/admin/integrations/webhooks) and Manage API Keys (/admin/integrations/api-keys, P4-04) extend the Integrations subgraph.

---

## J2 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J2-A: RBAC & Tenant Management | 8 | WaddayaPlatformAdmin, TenantAdmin, Admin |
| J2-B: Credentials, Audit & Feature Flags | 6 | WaddayaPlatformAdmin, TenantAdmin, Admin, System |
| J2-C: Workflow & Service Catalog Admin | 6 | TenantAdmin |
| J2-D: Data Privacy & Notifications | 7 | TenantAdmin |
| J2-E: Billing, Users & Integrations | 10 | TenantAdmin |
| **Total** | **37** | |
