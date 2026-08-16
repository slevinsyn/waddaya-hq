# Wone-ITSM — Process Diagrams: J4 SAP Error Surfacing

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J4 — SAP Error Surfacing
**Scope:** SAP event management (SM21/ST22 polling, classification, suppression), SAP connectivity via DestinationService
**Task IDs:** P1-04, P1-08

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
## 12. J4 SAP Event Management (SM21/ST22)

---
diagram: SAP Event Management
journey: J4
version: 3
type: process
tasks: P1-08
---

### Description

ITIL v4 Event Management pipeline for SAP system errors. A configurable scheduler (default poll interval: 5 minutes, configurable via POLL_INTERVAL_MINUTES env var) polls SAP SM21 system logs and ST22 ABAP short dumps via RFC through DestinationService. Auth uses DestinationService only — zero hardcoded credentials.

**Classification:** Raw events are classified into three severity levels based on the SAP system landscape tier. Production systems default to Exception, QA defaults to Warning, Dev defaults to Informational. These defaults are configurable per tenant.

**Filtering:** Classified events pass through suppression rules — configurable per tenant by transaction code, SAP client (e.g., ignore development client dumps), error pattern regex, and count-in-window thresholds. Suppressed events are ignored. Events that pass suppression enter threshold checking: Warning events auto-escalate to Exception if the count exceeds a configurable threshold within a time window.

**Outcome:** Only Exception-severity events auto-create ITSM incident tickets. The dashboard is notified of new incidents. All raw events (including suppressed and below-threshold events) are stored in the event_log table regardless of classification — the full audit trail is always preserved. The event dashboard shows a real-time stream with severity colour coding.

Tickets created by this pipeline contain: SID, client, T-code, error message, dump preview (truncated 500 chars), and event severity. Duplicate detection prevents the same dump ID from creating a second ticket.

```mermaid
%% Diagram: SAP Event Management (SM21/ST22) | Journey: J4 | Version: 3
flowchart TD
    subgraph Polling["Event Polling"]
        A(["Scheduler\nTrigger"]) --> B["Poll SAP Logs\nSM21 / ST22"]
        B --> C["Fetch New\nLog Entries"]
        C --> D["Classify Event\nSeverity"]
    end

    subgraph Filtering["Event Filtering"]
        D --> E{"Check Suppression\nRules"}
        E -->|"Suppressed"| F["Ignore Event"]
        E -->|"Allowed"| G{"Check Event\nThreshold"}
        G -->|"Below Threshold"| H["Store SAPEvent\n(No Ticket)"]
        G -->|"Threshold Breached"| I["Create Incident\nTicket"]
    end

    subgraph Outcome["Event Outcome"]
        I --> J["Notify ITSM\nDashboard"]
        J --> K[("Store\nSAPEvent")]
        H --> L(["End Process"])
        F --> L
        K --> L
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class D,I highlight
    class E,G decision
```

---

## 13. J4 SAP Connectivity via DestinationService

---
diagram: SAP Connectivity via DestinationService
journey: J4
version: 3
type: process
tasks: P1-04
---

### Description

Outbound SAP connectivity flow from the CAP backend through the DestinationService abstraction. All outbound calls to customer SAP systems route through this service — never via direct HTTP with stored credentials.

The CAP Backend Service calls DestinationService to resolve the target SAP system's connection details. Path 1 queries BTP Destination Service with OAuth token / service binding. Path 2 queries a self-managed sap_destinations PostgreSQL table and resolves credentials via SecretService. The application code making the RFC/OData call is identical after resolution.

Authentication credentials are obtained (path-agnostic), and the system determines the connectivity method. Four options are available depending on the deployment path and customer infrastructure: direct HTTPS to a cloud SAP system, on-premise routing through SAP Cloud Connector (available on both paths), on-premise connection via customer VPN or direct IP (Path 2 only, per ADR-002), and routing through SAP PI/PO or Integration Suite APIs (Path 2 only).

All four connectivity methods converge at the same point — calling RFC or OData services in the target SAP system. The response is returned to the UI.

Supported auth types: BasicAuthentication, OAuth2ClientCredentials, PrincipalPropagation. No SAP credentials are ever stored in PostgreSQL or application logs.

```mermaid
%% Diagram: SAP Connectivity via DestinationService | Journey: J4 | Version: 3
flowchart LR
    subgraph Request["Request Origin"]
        A(["User / UI\nApplication"]) --> B["CAP Backend\nService"]
    end

    subgraph Resolution["Destination Resolution"]
        B --> C["Resolve Destination\nvia DestinationService"]
        C --> D["Get Authentication\nCredentials"]
        D --> E{"Connectivity\nMethod?"}
    end

    subgraph Connectivity["SAP Connectivity"]
        E -->|"Cloud System"| F["Direct HTTPS to\nSAP Cloud System"]
        E -->|"On-Prem via\nCloud Connector"| G["Route Through\nCloud Connector"]
        E -->|"On-Prem via\nVPN / Direct IP"| H["Direct Connection\nvia Customer VPN"]
        E -->|"Via Integration\nSuite"| I["Route Through\nPI/PO APIs"]
        F --> J["Call RFC / OData\nin SAP System"]
        G --> J
        H --> J
        I --> J
    end

    subgraph Response["Response"]
        J --> K["Receive Response"]
        K --> L(["Return Data\nto UI"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class C,D highlight
    class E decision
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-04 | BTP Destination Service | 13 |
| P1-08 | SAP Error Auto-Surfacing (SM21/ST22) | 12 |

## Related Journey Files

- Incident tickets created by the event pipeline → see [J3 Incident Lifecycle](process-diagrams-J3-incident-lifecycle.md)
- DestinationService also used by SLA calendar fetch → see [J5 SLA Enforcement](process-diagrams-J5-sla-enforcement.md)
