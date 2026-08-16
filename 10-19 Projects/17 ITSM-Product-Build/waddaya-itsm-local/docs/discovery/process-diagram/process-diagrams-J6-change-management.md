# Wone-ITSM — Process Diagrams: J6 Change Management

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J6 — Change Management
**Scope:** Normal Change Management lifecycle — RFC submission, admin review, CAB approval, implementation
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
## 16. J6 Normal Change Management

---
diagram: Normal Change Management
journey: J6
version: 3
type: process
tasks: P1-06
---

### Description

Normal Change Management lifecycle following ITIL v4 practices. This covers the most common change type — planned changes that require review and CAB approval.

An End User submits a Request for Change (RFC). A Change Record is created with all mandatory ITIL fields. An Admin reviews the RFC for validity and completeness. Invalid requests are rejected with a mandatory reason. Valid requests proceed to the Change Advisory Board (CAB) review cycle: the change is scheduled for CAB review, the CAB meeting is held, and the board decides to approve or reject.

Rejected changes are returned to the requester. Approved changes enter the implementation phase: the team plans the implementation (including a rollback plan per P1-06), creates implementation task tickets, and executes the change.

Multi-stage approval uses canonical ADR-001 roles: EndUser submits, Admin approves initially, CAB provides the final gate. All approval stages send email notifications via BullMQ.

In Phase 2, Transport Request integration (P2-01) links TRs to change tickets and triggers automated TR movement through the SAP landscape on approval. CMDB integration (P2-09) adds affected CI linkage. Post Implementation Review (PIR) is conducted after execution.

```mermaid
%% Diagram: Normal Change Management | Journey: J6 | Version: 3
flowchart LR
    subgraph Submission["RFC Submission"]
        A(["End User\nSubmits RFC"]) --> B["Change Record\nCreated"]
        B --> C["Admin Review"]
    end

    subgraph Review["Review and Approval"]
        C --> D{"Valid Change\nRequest?"}
        D -->|"No"| E(["Reject RFC"])
        D -->|"Yes"| F["Schedule CAB\nReview"]
        F --> G["CAB Meeting"]
        G --> H{"CAB\nDecision"}
        H -->|"Reject"| E
    end

    subgraph Implementation["Implementation"]
        H -->|"Approve"| I["Plan\nImplementation"]
        I --> J["Create Implementation\nTasks"]
        J --> K(["Execute\nChange"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class D,H decision
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-06 | Service Request and Change Mgmt | 16 |

## Related Journey Files

- Service requests that trigger changes → see [J7 Service Request](process-diagrams-J7-service-request.md)
- Phase 2: Transport Request integration (P2-01) and CMDB linkage (P2-09) extend this diagram
