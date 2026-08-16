# Wone-ITSM — Process Diagrams: J5 SLA Enforcement

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J5 — SLA Enforcement
**Scope:** SLA breach email notification via BullMQ, SLA timer lifecycle with monitoring and escalation
**Task IDs:** P1-05, P1-10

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
## 14. J5 SLA Breach and Email Notification (BullMQ)

---
diagram: SLA Breach Email Notification
journey: J5
version: 3
type: process
tasks: P1-05, P1-10
---

### Description

Asynchronous email notification flow triggered by an SLA breach event. When the SLA monitoring engine detects a breach, it sets the breach flag on the ticket and triggers the configured escalation rule.

The escalation rule creates an email job in the BullMQ async queue. A background BullMQ worker picks up the job (separate process, does not block the API), loads the appropriate notification template for the breach type, generates the email content with ticket details and breach context, and sends the email notification.

Email routing is path-agnostic: Path 1 routes outbound email via a BTP Destination Service entry. Path 2 routes via a configurable SMTP relay (env-configured, no hardcoded credentials). Neither path uses direct SMTP calls with hardcoded credentials.

The notification reaches the assigned resolver group's Team Lead or manager. If the email server is temporarily unavailable, the BullMQ queue retries gracefully.

```mermaid
%% Diagram: SLA Breach Email Notification | Journey: J5 | Version: 3
flowchart LR
    subgraph Breach_Detection["Breach Detection"]
        A(["SLA Breach\nDetected"]) --> B["Set Breach\nFlag"]
        B --> C["Trigger Escalation\nRule"]
    end

    subgraph Email_Pipeline["Email Pipeline (BullMQ)"]
        C --> D["Create Email Job"]
        D --> E["BullMQ Worker\nPicks Up Job"]
        E --> F["Load Notification\nTemplate"]
        F --> G["Generate Email\nContent"]
        G --> H["Send Email\nNotification"]
    end

    H --> I(["Notify Team Lead\n/ Manager"])

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class D,E highlight
```

---

## 15. J5 SLA Timer — Incident Lifecycle with SLA

---
diagram: SLA Timer Incident Lifecycle
journey: J5
version: 3
type: process
tasks: P1-05
---

### Description

SLA timer lifecycle from incident creation through continuous monitoring and breach response.

When an incident is created, its priority is assigned (auto-calculated from Urgency x Impact). The SLA timer starts immediately, and the timer record is stored in the database. The monitoring engine continuously checks whether the SLA has been breached.

If no breach is detected, monitoring continues. When a breach is detected, the system sets the breach flag on the ticket, triggers the configured escalation rule, notifies the assigned resolver group and Team Lead (via the BullMQ email pipeline shown in Diagram 14), and may update the ticket's priority or reassign it to a higher-tier group.

In Phase 2, the SLA Policy Engine (P2-08) replaces the hardcoded timer with a configurable policy resolved from a priority x service category matrix (SLAPolicyMatrix). The SAP Business Calendar integration (P2-05) adds business-hours-aware countdown — the timer pauses outside business hours and on public holidays, using factory calendar data fetched from SAP systems via DestinationService and cached in Redis.

```mermaid
%% Diagram: SLA Timer Incident Lifecycle | Journey: J5 | Version: 3
flowchart TD
    subgraph SLA_Start["SLA Initialisation"]
        A(["Incident\nCreated"]) --> B["Priority\nAssigned"]
        B --> C["Start SLA\nTimer"]
        C --> D[("Store SLA Timer\nin Database")]
    end

    subgraph SLA_Monitoring["SLA Monitoring"]
        D --> E{"SLA Breach\nDetected?"}
        E -->|"No"| F["Continue\nMonitoring"]
        F --> E
    end

    subgraph Breach_Response["Breach Response"]
        E -->|"Yes"| G["Set Breach\nFlag"]
        G --> H["Trigger Escalation\nRule"]
        H --> I["Notify Resolver Group\n/ Team Lead"]
        I --> J(["Update Ticket Priority\nor Assignment"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class E decision
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-05 | Incident Management (SLA timer) | 14, 15 |
| P1-10 | Email Integration | 14 |

## Related Journey Files

- Incident lifecycle that triggers SLA start → see [J3 Incident Lifecycle](process-diagrams-J3-incident-lifecycle.md)
- Phase 2: SLA Policy Engine (P2-08) and SAP Business Calendar (P2-05) extend these diagrams
