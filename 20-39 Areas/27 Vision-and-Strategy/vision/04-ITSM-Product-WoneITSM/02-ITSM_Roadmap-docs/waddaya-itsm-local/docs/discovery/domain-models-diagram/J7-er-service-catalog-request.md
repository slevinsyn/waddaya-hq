---
diagram: Service Catalog & Request Management
journey: J7
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 9
---

## Description

The Service Catalog & Request Management domain provides a self-service portal for end users to request IT services, HR actions, finance queries, and SAP user provisioning. It implements a multi-stage approval workflow and domain-specific fulfilment extensions.

**ServiceCategory** organises the catalog into a tree structure via a self-referential `parent_id`. Each category belongs to a tenant, has a name, an optional icon reference, and an active flag. **ServiceItem** is a requestable offering within a category. Items define a dynamic form schema (JSONB), visibility roles (which RBAC roles can see the item), a fulfilment type (Manual, Automated, or Hybrid), an approval-required flag, a link to a **FulfillmentWorkflow**, and an optional SLA policy reference.

**FulfillmentWorkflow** defines the execution steps for automated or hybrid fulfilment: a name, a JSONB step definition, the assigned team, and an optional SLA policy.

**ServiceRequest** is the runtime instance of a service item request. It captures the requesting user, the status lifecycle (Submitted → PendingApproval → Approved/Rejected → InProgress → Completed → Closed), the submitted form data (JSONB), and creation/completion timestamps. Each request may have one or more **ApprovalStage** records that define a multi-level approval chain with stage ordering, approver role, decision, rejection reason, and timestamps.

Domain-specific extensions use a one-to-one relationship off ServiceRequest. **SAPUserRequest** handles SAP user provisioning: the SAP username, target system, requested roles, BAPI call status, and BAPI response payload. Each SAP request may spawn multiple **SAPRoleValidation** records that confirm whether each requested role exists and is valid in the target system. **HRRequest** handles onboarding/offboarding with a joiner name, start date, and a JSONB checklist status. **FinanceRequest** handles invoice and payroll queries with a reference number, query details, and resolution text.

**Entities (9):** ServiceCategory, ServiceItem, FulfillmentWorkflow, ServiceRequest, ApprovalStage, SAPUserRequest, SAPRoleValidation, HRRequest, FinanceRequest.

**Cross-journey references:**
- DSARRequest.service_request_id → ServiceRequest (J1 → J7) — DSAR fulfilment via service catalog
- ServiceItem.sla_policy_ref → SLAPolicy (J5) — request SLA governance
- ServiceItem.workflow_id → FulfillmentWorkflow (internal) — fulfilment automation
- FulfillmentWorkflow.sla_policy_ref → SLAPolicy (J5) — workflow SLA
- ServiceRequest.requested_by → User (J1) — requester identity
- ApprovalStage.decided_by → User (J1) — approver identity

```mermaid
%% Diagram: J7 Service Catalog & Request Management | Journey: J7 | Version: 3
erDiagram
    ServiceCategory {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        UUID parent_id FK "Self-ref hierarchy"
        VARCHAR icon
        BOOLEAN active
    }
    ServiceItem {
        UUID id PK
        UUID category_id FK
        UUID tenant_id FK
        VARCHAR name
        TEXT description
        JSONB form_schema
        TEXT_ARRAY visibility_roles
        ENUM fulfillment_type "Manual Automated Hybrid"
        BOOLEAN approval_required
        UUID workflow_id FK
        UUID sla_policy_ref FK "Cross-ref J5"
    }
    FulfillmentWorkflow {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        JSONB steps
        VARCHAR assigned_team
        UUID sla_policy_ref FK
    }
    ServiceRequest {
        UUID id PK
        UUID tenant_id FK
        UUID item_id FK
        UUID requested_by FK
        ENUM status "Submitted PendingApproval Approved Rejected InProgress Completed Closed"
        JSONB form_data
        TIMESTAMP created_at
        TIMESTAMP completed_at
    }
    ApprovalStage {
        UUID id PK
        UUID request_id FK
        INTEGER stage_order
        VARCHAR approver_role
        UUID decided_by FK
        ENUM status "Pending Approved Rejected"
        TEXT rejection_reason
        TIMESTAMP decided_at
    }
    SAPUserRequest {
        UUID id PK
        UUID request_id FK
        VARCHAR sap_username
        VARCHAR sap_system_id
        TEXT_ARRAY roles_requested
        ENUM bapi_call_status "Pending Success Failed"
        JSONB bapi_response
    }
    SAPRoleValidation {
        UUID id PK
        UUID request_id FK "FK to SAPUserRequest"
        VARCHAR role_name
        BOOLEAN valid
        TIMESTAMP validated_at
        TEXT error_message
    }
    HRRequest {
        UUID id PK
        UUID request_id FK
        ENUM request_type "Onboarding Offboarding Query"
        VARCHAR joiner_name
        DATE start_date
        JSONB checklist_status
    }
    FinanceRequest {
        UUID id PK
        UUID request_id FK
        ENUM request_type "InvoiceQuery PayrollQuery"
        VARCHAR reference_number
        TEXT query_details
        TEXT resolution
    }

    ServiceCategory ||--o{ ServiceItem : "contains"
    ServiceCategory }o--o| ServiceCategory : "parent"
    ServiceItem ||--o{ ServiceRequest : "requested"
    ServiceItem }o--|| FulfillmentWorkflow : "fulfilled by"
    ServiceRequest ||--o{ ApprovalStage : "approval"
    ServiceRequest ||--o| SAPUserRequest : "sap"
    ServiceRequest ||--o| HRRequest : "hr"
    ServiceRequest ||--o| FinanceRequest : "finance"
    SAPUserRequest ||--o{ SAPRoleValidation : "validates"
```
