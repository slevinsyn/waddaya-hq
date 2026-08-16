# Wone-ITSM — Process Diagrams: J2 Platform Administration

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J2 — Platform Administration
**Scope:** Access control, combined security overview, secrets loading, audit logging, security workflow
**Task IDs:** P1-09, P1-11, P1-12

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
## 4. J2 Access Control — Role Assignment

---
diagram: Access Control Role Assignment
journey: J2
version: 3
type: process
tasks: P1-09
---

### Description

Role assignment workflow for a TenantAdmin managing user permissions within their tenant scope. Navigation: /admin/roles-permissions.

The TenantAdmin logs in via their configured identity provider, opens the admin console, and selects a user. They then select from the six canonical roles defined in P1-09: WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser. Before the role mapping is saved, the system validates tenant scope — ADR-005 RLS ensures a TenantAdmin can only assign roles within their own tenant boundary.

The RoleMapping table stores: user_id, role_id, tenant_id, assigned_by, assigned_at. The assigned_by field maintains the audit trail of who performed the assignment. CDS @restrict annotations enforce the assigned canonical role on the user's next API request.

```mermaid
%% Diagram: Access Control Role Assignment | Journey: J2 | Version: 3
flowchart LR
    subgraph Role_Assignment["J2 Access Control (P1-09)"]
        A(["TenantAdmin"]) --> B["Login via\nIdentity Provider"]
        B --> C["Open Admin Console"]
        C --> D["Select User"]
        D --> E["Select Canonical Role"]
        E --> F["Validate Tenant\nScope"]
        F --> G[("Save RoleMapping")]
        G --> H(["Permissions\nActivated"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class E,F highlight
```

---

## 5. J2 Combined Security Overview

---
diagram: Combined Security Overview
journey: J2
version: 3
type: process
tasks: P1-09, P1-11, P1-12
---

### Description

High-level view of the three security pillars of the Wone-ITSM platform. After a user authenticates through their identity provider and the INL normalises the token, the application interacts with three security services.

The RBAC Engine reads canonical roles from the normalised token and enforces CDS @restrict annotations. Role mappings are stored in the RoleMapping table per tenant. SecretService manages application secrets — API keys, database credentials, third-party tokens — and is abstracted behind an interface so that both Path 1 (BTP Credential Store) and Path 2 (encrypted .env.vault) work transparently. AuditService captures all security-sensitive actions in an immutable audit log, with Path 1 using SAP's managed tamper-proof log and Path 2 using a PostgreSQL insert-only table with SHA-256 hash chain.

```mermaid
%% Diagram: Combined Security Overview | Journey: J2 | Version: 3
flowchart LR
    subgraph Security_Overview["J2 Combined Security"]
        User(["User"]) --> IdP["Identity Provider\n(via INL)"]
        IdP --> App["Application"]
        App --> RBAC["RBAC Engine"]
        App --> SS["SecretService"]
        App --> AS["AuditService"]
        RBAC --> RM[("RoleMapping")]
        SS --> Secrets[("Secrets")]
        AS --> AL[("Audit Logs")]
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class SS,AS highlight
```

**Path-agnostic — see ADR-002 for per-path implementation.**

---

## 6. J2 Secrets Loading via SecretService

---
diagram: Secrets Loading via SecretService
journey: J2
version: 3
type: process
tasks: P1-11
---

### Description

Application startup sequence for loading secrets into memory. On startup, the application loads its configuration and then reads the DEPLOYMENT_PATH environment variable to determine which SecretService implementation to use.

Path 1 calls the BTP Credential Store REST API to fetch all application secrets. Path 2 loads an encrypted .env.vault file from the filesystem and decrypts it using a master key stored in the OS keyring (never in the codebase or Docker image). Both paths converge at the same point — secrets are stored in an in-memory cache. Application code after this point is identical regardless of deployment path. This is the core value of the SecretService abstraction.

The startup routine validates that all required secrets are present before the app begins accepting requests. If any secret is unavailable, the app fails to start with a clear error message (P1-11 acceptance criteria).

```mermaid
%% Diagram: Secrets Loading via SecretService | Journey: J2 | Version: 3
flowchart TD
    subgraph Startup["P1-11 / ADR-002 — Secrets Loading via SecretService"]
        A(["Application Startup"]) --> B["Load Application\nConfig"]
        B --> C{"Detect Deployment\nPath"}
        C -->|"Path 1"| D1["Call BTP Credential\nStore REST API"]
        C -->|"Path 2"| D2["Load Encrypted\n.env.vault"]
        D2 --> D3["Decrypt With Master\nKey From OS Keyring"]
        D1 --> E["Store in\nMemory Cache"]
        D3 --> E
        E --> F(["Application Ready"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class C decision
    class D1,D2 highlight
```

**TD layout:** Startup sequence is inherently top-down.

---

## 7. J2 Audit Logging via AuditService

---
diagram: Audit Logging via AuditService
journey: J2
version: 3
type: process
tasks: P1-12
---

### Description

Audit trail capture flow from user action through to persistent audit storage. When a user performs an action, the API request passes through authorisation checks (CDS @restrict). After the business operation executes, an AuditEntry is created with eight fields: actor, action, target, idp_source, tenant_id, timestamp, ip_address, metadata.

The idp_source field is mandatory per ADR-001 — every audit entry must record whether the originating user authenticated via IAS or Keycloak. This is critical for security traceability across both deployment paths.

The entry is then sent to AuditService. Path 1 uses SAP's BTP Audit Log Service (tamper-proof, SAP-managed). Path 2 uses a PostgreSQL audit_log table with an insert-only database user (no UPDATE or DELETE privileges granted) and a SHA-256 hash chain that makes tampering detectable. ADR-002 documents this trade-off explicitly: Path 1 is tamper-proof, Path 2 is tamper-evident.

Events captured include: role changes, user create/delete, ticket deletion, configuration changes, and failed login attempts.

```mermaid
%% Diagram: Audit Logging via AuditService | Journey: J2 | Version: 3
flowchart LR
    subgraph Audit_Flow["P1-12 / ADR-002 — Audit Logging via AuditService"]
        A(["User Action"]) --> B["API Request"]
        B --> C["Authorisation Check\n(CDS @restrict)"]
        C --> D["Business Operation"]
        D --> E["Create Audit Entry"]
        E --> F["Send via\nAuditService"]
        F --> G(["Audit Log\nPersisted"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class E,F highlight
```

**AuditEntry Fields:** actor, action, target, idp_source, tenant_id, timestamp, ip_address, metadata.

---

## 8. J2 Security and Access Combined Workflow

---
diagram: Security and Access Combined Workflow
journey: J2
version: 3
type: process
tasks: P1-09, P1-11, P1-12
---

### Description

Composite workflow showing the full security lifecycle of the platform in a single view. The diagram has three phases.

**System Initialisation:** On startup, the application initialises, fetches secrets via SecretService (path-agnostic), and caches them in memory. Once secrets are loaded and validated, the system enters the ready state.

**Admin Role Management (left lane):** A TenantAdmin logs in via their identity provider, opens the admin console, assigns a canonical role to a user, validates the assignment is within the admin's tenant scope (RLS boundary), and saves the RoleMapping record.

**User Action Audit (right lane):** When any user performs an action, the system runs an authorisation check, executes the business operation, creates an AuditEntry with full context (including idp_source), and sends the event via AuditService.

The two-lane split after "System Ready" shows these two runtime concerns operating independently and concurrently.

```mermaid
%% Diagram: Security and Access Combined Workflow | Journey: J2 | Version: 3
flowchart TD
    subgraph Startup["System Initialisation"]
        A(["System Start"]) --> B["Initialise\nApplication"]
        B --> C["Fetch Secrets\nvia SecretService"]
        C --> D["Cache Secrets\nin Application"]
        D --> E{"System Ready"}
    end

    subgraph Admin_Lane["Admin Role Management"]
        E -->|"Admin Path"| F["TenantAdmin Login\nvia Identity Provider"]
        F --> G["Open Admin\nConsole"]
        G --> H["Assign Role\nto User"]
        H --> I["Validate Tenant\nScope"]
        I --> J[("Save\nRoleMapping")]
    end

    subgraph Audit_Lane["User Action Audit"]
        E -->|"User Path"| K["User Performs\nAction"]
        K --> L["Authorisation\nCheck"]
        L --> M["Execute Business\nOperation"]
        M --> N["Create\nAuditEntry"]
        N --> O["Send Event\nvia AuditService"]
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class C,O highlight
    class E decision
```

**Path-agnostic — see ADR-002 for per-path implementation of SecretService and AuditService.**

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-09 | Access Control — Canonical Roles | 4, 5, 8 |
| P1-11 | Credential Store / SecretService | 5, 6, 8 |
| P1-12 | Audit Log / AuditService | 5, 7, 8 |
