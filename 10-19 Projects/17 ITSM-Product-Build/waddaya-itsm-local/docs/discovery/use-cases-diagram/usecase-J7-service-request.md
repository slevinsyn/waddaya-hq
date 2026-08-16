---
document: Wone-ITSM — J7 Service Request Management Use Case Diagrams
journey: J7
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-06, P1-12, P2-02
---

# J7 — Service Request Management

> **Canonical roles used:** EndUser, TeamLead, Admin, Agent, TenantAdmin, System
> **External systems:** SAP System (BAPI user provisioning calls)
> **Related journeys:** J2-C (service catalog admin — TenantAdmin configures categories, items, workflows, SLA policies), J5 (SLA timer on service requests)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J7-A: Catalog Browsing & Request Submission

### Description

Covers the end-user experience of browsing the service catalog and submitting service requests. EndUser browses the service catalog (list view with search), drills into service categories, and views service item details including description, expected fulfillment time, and approval requirements. Before submitting, EndUser previews the fulfillment workflow to understand the steps involved. EndUser fills in the dynamic request form (rendered from the item's `form_schema` JSONB field), reviews the completed form, and submits. On submission, the system starts the approval workflow if `approval_required` is true, or auto-starts the fulfillment workflow if no approval is needed. EndUser tracks request status and views their request history.

### Actors

- **EndUser** — browses catalog, views categories, views item details, previews workflow, fills form, reviews and submits, tracks status, views own requests
- **System** (inside boundary) — starts approval workflow, starts fulfillment workflow

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Browse Service Catalog | EndUser | /service-requests/catalog | P1-06 |
| 2 | Browse Service Categories | EndUser | /service-requests/catalog/categories | P1-06 |
| 3 | View Service Item Details | EndUser | /service-requests/catalog/items | P1-06 |
| 4 | Preview Fulfillment Workflow | EndUser | /service-requests/catalog/:itemId/workflow-preview | P1-06 |
| 5 | Fill Request Form | EndUser | /service-requests/catalog/:itemId/form | P1-06 |
| 6 | Review and Submit Request | EndUser | /service-requests/catalog/:itemId/review-and-submit | P1-06 |
| 7 | Track Request Status | EndUser | /service-requests/:requestId/details | P1-06 |
| 8 | View My Requests | EndUser | /service-requests/my-requests | P1-06 |

```mermaid
%% Diagram: J7-A Catalog Browsing & Request Submission | Journey: J7 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph CatalogBrowse ["Catalog & Discovery"]
            UC1["Browse\nService Catalog"]
            UC2["Browse Service\nCategories"]
            UC3["View Service\nItem Details"]
            UC4["Preview Fulfillment\nWorkflow"]
        end
        subgraph Submit ["Request Submission"]
            UC5["Fill\nRequest Form"]
            UC6["Review and\nSubmit Request"]
            UC7["Track\nRequest Status"]
            UC8["View\nMy Requests"]
        end
    end

    EU --> UC1
    EU --> UC2
    EU --> UC3
    EU --> UC4
    EU --> UC5
    EU --> UC6
    EU --> UC7
    EU --> UC8
```

---

## J7-B: Approval, Fulfillment & SAP Provisioning

### Description

Covers request approval, fulfillment, and SAP user provisioning. TeamLead and Admin review pending requests and approve or reject them. Agent and TeamLead view approval stage details for multi-step approval workflows. Agent fulfills approved requests by executing fulfillment tasks (the SCTASK equivalent — individual work items within a fulfillment workflow). For SAP User Access Request service items (P2-02), the system auto-triggers SAP user provisioning on approval: it validates the requested SAP roles against the live role list from the target SAP system and creates the user or assigns roles via BAPI calls (BAPI_USER_CREATE1, BAPI_USER_ACTGRPS_ASSIGN). Agent views request history and audit log for traceability.

### Actors

- **TeamLead** — approves/rejects requests, views approval stages
- **Admin** — approves/rejects requests
- **Agent** — fulfills requests, executes fulfillment tasks, views approval stages, views history and audit log
- **TenantAdmin** — views request audit log
- **System** (inside boundary) — starts approval workflow, starts fulfillment workflow, triggers SAP user provisioning, validates SAP roles, fetches SAP role list
- **External: SAP System** — target of BAPI user provisioning calls

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Approve/Reject Request | TeamLead, Admin | /service-requests/approvals | P1-06 |
| 2 | View Approval Stages | Agent, TeamLead | /service-requests/:requestId/approval-stages | P1-06 |
| 3 | Fulfill Request | Agent | /service-requests/:requestId/fulfillment | P1-06 |
| 4 | Execute Fulfillment Tasks | Agent | /service-requests/:requestId/tasks | P1-06 |
| 5 | SAP User Provisioning | System | /service-requests/:requestId/sap-provisioning | P2-02 |
| 6 | Validate SAP Roles | System | — | P2-02 |
| 7 | Fetch SAP Role List | System | — | P2-02 |
| 8 | Start Approval Workflow | System | — | P1-06 |
| 9 | Start Fulfillment Workflow | System | — | P1-06 |
| 10 | View Request History | Agent | /service-requests/:requestId/history | P1-06 |
| 11 | View Request Audit Log | Agent, TenantAdmin | /service-requests/:requestId/audit-log | P1-12 |

```mermaid
%% Diagram: J7-B Approval, Fulfillment & SAP Provisioning | Journey: J7 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    TL(["TeamLead"])
    AD(["Admin"])
    AG(["Agent"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Approve/Reject\nRequest"]
        UC2["View\nApproval Stages"]
        UC3["Fulfill\nRequest"]
        UC4["Execute\nFulfillment Tasks"]
        UC5["SAP User\nProvisioning"]
        UC6["Validate\nSAP Roles"]
        UC7["Start Approval\nWorkflow"]
        UC8["Start Fulfillment\nWorkflow"]
    end

    ExtSAP{{"SAP System"}}

    TL --> UC1
    TL --> UC2
    AD --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4

    UC5 -->|"«include»"| UC6
    UC5 --> ExtSAP
    UC1 -->|"«include»"| UC8
```

---

## J7 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J7-A: Catalog Browsing & Request Submission | 8 | EndUser, System |
| J7-B: Approval, Fulfillment & SAP Provisioning | 11 | TeamLead, Admin, Agent, System |
| **Total** | **19** | |
