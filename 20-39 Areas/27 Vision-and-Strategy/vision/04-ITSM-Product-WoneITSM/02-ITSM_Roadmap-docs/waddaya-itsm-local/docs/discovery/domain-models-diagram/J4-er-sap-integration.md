---
diagram: SAP Integration Domain
journey: J4
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 9
---

## Description

The SAP Integration domain connects the ITSM platform to SAP backend systems. It handles RFC/HTTP connectivity, system log ingestion, event classification, suppression logic, and threshold-based alerting.

**SAPDestination** represents a configured connection to an SAP system. Each destination has a name, a connection type (RFC or HTTP), a deployment path (Cloud or OnPremise), host details, and a reference to an **AuthType** that defines the authentication mechanism. AuthType supports Basic, OAuth2 Client Credentials, X.509 certificates, and Principal Propagation. The `credential_ref` on AuthType links to the J2 SecretReference entity, ensuring that credentials are never stored in the ITSM database.

**ConnectionTest** logs the result of each connectivity check against a destination — success or failure, with an error message and the identity of the tester.

**SAPEvent** is the core ingestion entity. Events are polled from SM21 (system log) or ST22 (ABAP short dumps) via RFC. Each event records the source system (SID and client), a transaction code, a message text, an optional dump preview, an optional ABAP class, and the occurrence timestamp. Events are classified by an **EventSeverity** lookup that maps Info/Warning/Exception levels to incident priority (P1–P4) and landscape tier. The `ticket_id` field links to an auto-created incident when threshold rules fire. A self-referential `duplicate_of` FK enables deduplication. The `suppressed` flag marks events that matched a suppression rule.

**SuppressionRule** allows tenants to silence known-noisy events by pattern, transaction code, client, or count-within-window. Each rule specifies which log source it applies to, a human-readable reason, and an active toggle. **EventThreshold** defines the auto-incident-creation policy: the severity level, the maximum number of events allowed per time window, whether to auto-create an incident, and an optional escalation severity override.

**SAPNote** (Phase 4) stores SAP Note metadata with a pgvector embedding for semantic search, linking the knowledge base to SAP's official documentation.

**Entities (9):** SAPDestination, ConnectionTest, AuthType, SAPEvent, EventSeverity, SuppressionRule, EventThreshold, SAPNote, Tenant.

**Cross-journey references:**
- AuthType.credential_ref → SecretReference (J2) — credential storage abstraction
- SAPEvent.ticket_id → Ticket (J3) — auto-created incident from SAP event
- SAPDestination is consumed by SAPSystem.destination_id (CMDB) — system connectivity
- SAPNote embeddings are surfaced alongside J8 KB/KEDB search results

```mermaid
%% Diagram: J4 SAP Integration Domain | Journey: J4 | Version: 3
erDiagram
    Tenant {
        UUID id PK
        VARCHAR name
    }
    SAPDestination {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        ENUM type "RFC HTTP"
        UUID auth_type_id FK
        ENUM path "Cloud OnPremise"
        VARCHAR host
        VARCHAR client
        VARCHAR system_number
    }
    ConnectionTest {
        UUID id PK
        UUID destination_id FK
        TIMESTAMP tested_at
        ENUM result "Success Failure"
        TEXT error_message
        UUID tested_by FK
    }
    AuthType {
        UUID id PK
        ENUM type "Basic OAuth2ClientCredentials X509 PrincipalPropagation"
        UUID credential_ref FK "Links to J2 SecretReference"
    }
    SAPEvent {
        UUID id PK
        UUID tenant_id FK
        UUID destination_id FK
        ENUM source "SM21 ST22"
        UUID severity_id FK
        VARCHAR sap_sid
        VARCHAR sap_client
        VARCHAR transaction_code
        TEXT message_text
        VARCHAR dump_preview
        VARCHAR abap_class
        TIMESTAMP occurred_at
        UUID ticket_id FK "Auto-created incident"
        BOOLEAN suppressed
        UUID duplicate_of FK "Self-ref dedup"
    }
    EventSeverity {
        UUID id PK
        ENUM level "Info Warning Exception"
        ENUM priority_mapping "P1 P2 P3 P4"
        ENUM landscape_tier "Production QA Development"
    }
    SuppressionRule {
        UUID id PK
        UUID tenant_id FK
        ENUM rule_type "Pattern TCode Client CountInWindow"
        VARCHAR pattern
        VARCHAR suppress_tcode
        VARCHAR suppress_client
        INTEGER count_threshold
        INTEGER window_minutes
        ENUM source "SM21 ST22 Both"
        TEXT reason
        BOOLEAN active
    }
    EventThreshold {
        UUID id PK
        UUID tenant_id FK
        ENUM severity_level "Info Warning Exception"
        INTEGER max_events_per_window
        INTEGER window_minutes
        BOOLEAN auto_incident
        ENUM escalate_severity "Info Warning Exception"
    }
    SAPNote {
        UUID id PK
        VARCHAR note_number
        VARCHAR title
        TEXT_ARRAY component_list
        TEXT description
        VARCHAR document_type
        VARCHAR portal_url
        VECTOR embedding "pgvector 384d"
        TIMESTAMP refreshed_at
    }

    Tenant ||--o{ SAPDestination : "owns"
    SAPDestination ||--o{ ConnectionTest : "tested"
    SAPDestination ||--o{ SAPEvent : "emits"
    SAPDestination }o--|| AuthType : "authenticates via"
    AuthType }o--o| SecretReference : "credential ref"
    SAPEvent }o--|| EventSeverity : "classified"
    SAPEvent }o--o| Ticket : "creates incident"
    SAPEvent }o--o| SAPEvent : "duplicate of"
    Tenant ||--o{ SuppressionRule : "defines"
    Tenant ||--o{ EventThreshold : "configures"
```
