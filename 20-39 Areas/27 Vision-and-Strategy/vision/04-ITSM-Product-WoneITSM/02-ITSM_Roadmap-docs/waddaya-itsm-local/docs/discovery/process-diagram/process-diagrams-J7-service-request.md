# Wone-ITSM — Process Diagrams: J7 Service Request

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J7 — Service Request
**Scope:** Service request fulfillment — catalog browsing, approval workflow, agent fulfillment, closure
**Task IDs:** P1-06

---

## Conventions

**Path-Agnostic Service Names (ADR-002):** All diagrams use interface names rather than BTP-specific service names.

| Interface Name | Path 1 Implementation | Path 2 Implementation |
|---|---|---|
| SecretService | BTP Credential Store REST API | Encrypted .env.vault decrypted at startup with master key from OS keyring |
| AuditService | BTP Audit Log Service via @sap/audit-logging (tamper-proof, SAP-managed) | PostgreSQL audit_log table, insert-only DB user, SHA-256 hash chain (tamper-evident) |
| DestinationService | BTP Destination Service + Cloud Connector | Self-managed sap_destinations table, credentials via SecretService |

**Canonical Roles (P1-09):** WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser.

> Full conventions and cross-journey index: [process-diagrams-INDEX.md](process-diagrams-INDEX.md)

---
## 17. J7 Service Request Fulfillment

---
diagram: Service Request Fulfillment
journey: J7
version: 3
type: process
tasks: P1-06
---

### Description

Service request lifecycle from catalog browsing through approval workflow to fulfillment and closure. The Service Catalog is a first-class CDS entity (P1-06) with the structure: ServiceCategory → ServiceItem → FulfillmentWorkflow. Each ServiceItem has: title, description, custom_form_schema (JSON), approval_workflow_ref, sla_policy_ref, visibility_roles[], and fulfillment_type (manual, automated, hybrid). Catalog items are configurable per tenant by the TenantAdmin role.

An End User opens the service catalog and browses categories. They select a service item, fill in the item-specific request form, and submit the request. A Service Request Record is created.

If the service item's configuration requires approval (based on its approval_workflow_ref), the request enters the approval workflow. Multi-stage approval uses canonical roles: EndUser submits → Admin approves. If rejected, the request is returned with a reason. If no approval is required, or once approved, the fulfillment workflow begins.

Tasks are assigned to Agents for execution. The agents execute the fulfillment tasks, deliver the requested service, and close the request.

In Phase 2, SAP User Provisioning (P2-02) adds a decision branch after approval: if the service item is an SAP User Request, the system calls SAP BAPI for automated user provisioning. EndUsers can also preview the fulfillment workflow before submitting at /service-requests/catalog/:itemId/workflow-preview.

```mermaid
%% Diagram: Service Request Fulfillment | Journey: J7 | Version: 3
flowchart TD
    subgraph Catalog["Service Catalog"]
        A(["End User Opens\nService Catalog"]) --> B["Browse Service\nCategories"]
        B --> C["Select Service\nItems"]
        C --> D["Fill Request\nForm"]
        D --> E["Submit\nRequest"]
    end

    subgraph Approval["Approval Workflow"]
        E --> F["Create Service\nRequest Record"]
        F --> G{"Approval\nRequired?"}
        G -->|"No"| J["Start Fulfillment\nWorkflow"]
        G -->|"Yes"| H["Approval\nWorkflow"]
        H --> I{"Approved?"}
        I -->|"No"| K(["Reject\nRequest"])
        I -->|"Yes"| J
    end

    subgraph Fulfillment["Fulfillment"]
        J --> L["Assign Tasks\nto Agent"]
        L --> M["Execute Fulfillment\nTasks"]
        M --> N["Deliver Requested\nService"]
        N --> O(["Close Service\nRequest"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class L highlight
    class G,I decision
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-06 | Service Request and Change Mgmt | 17 |

## Related Journey Files

- Approved requests that require system changes → see [J6 Change Management](process-diagrams-J6-change-management.md)
- Phase 2: SAP User Provisioning (P2-02) adds BAPI call branch after approval
