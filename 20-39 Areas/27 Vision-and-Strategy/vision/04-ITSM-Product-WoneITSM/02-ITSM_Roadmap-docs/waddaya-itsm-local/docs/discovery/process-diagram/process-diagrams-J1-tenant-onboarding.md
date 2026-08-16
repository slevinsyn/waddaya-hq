# Wone-ITSM — Process Diagrams: J1 Tenant Onboarding

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J1 — Tenant Onboarding
**Scope:** Authentication architecture, tenant onboarding flow, Keycloak auth sequence
**Task IDs:** P1-01, P1-02, P2-06, P2-07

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
## 1. J1 Auth Architecture (Block Diagram)

---
diagram: Auth Architecture
journey: J1
version: 3
type: process
tasks: P1-01, P1-02
---

### Description

High-level architecture block diagram showing how all three identity providers (SAP IAS, Keycloak, Local Auth Service) feed tokens into the Identity Normalisation Layer (INL), which produces a standardised internal JWT consumed by the RBAC Engine and the CAP Backend Service. This diagram is the architectural anchor referenced by ADR-001.

The INL is the single auth gateway. The CAP backend never receives a raw IdP token directly. All three providers produce different token formats (XSUAA OAuth JWT, Keycloak JWT, Local Auth JWT), but the backend only ever sees the normalised token schema: sub, tenant_id, email, roles[], idp_source, display_name, iat, exp. The idp_source claim is for audit logging only — no business logic branches on it.

```mermaid
%% Diagram: Auth Architecture | Journey: J1 | Version: 3
flowchart LR
    subgraph Identity_Providers["Identity Providers"]
        IAS["SAP IAS\n(XSUAA OAuth JWT)"]
        KC["Keycloak\n(JWT)"]
        LA["Local Auth Service\n(JWT)"]
    end

    subgraph Core_Platform["Platform Core"]
        INL["Identity Normalisation\nLayer"]
        RBAC["RBAC Engine"]
        BE["Backend Service\n(SAP CAP)"]
    end

    User(["User"]) -->|"Login"| IAS
    User -->|"Login"| KC
    User -->|"Login"| LA

    IAS -->|"XSUAA JWT"| INL
    KC -->|"Keycloak JWT"| INL
    LA -->|"Local JWT"| INL

    INL -->|"Normalised Token"| RBAC
    RBAC -->|"Authorised Request"| BE

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class INL,RBAC highlight
```

---

## 2. J1 Onboard Flow

---
diagram: Tenant Onboarding Flow
journey: J1
version: 3
type: process
tasks: P1-01, P2-06, P2-07
---

### Description

End-to-end tenant onboarding process from tenant creation through identity provider setup and data privacy consent.

After a tenant is created, the system detects the deployment path (Path 1 BTP vs Path 2 self-hosted) by reading the DEPLOYMENT_PATH env var (ADR-002, P2-06). This determines which service implementations (SecretService, AuditService, DestinationService) are configured for the tenant. The admin then sets up identity by selecting a provider (SAP IAS, Keycloak, or Local Auth), testing the connection, and saving the identity config.

Before onboarding is marked complete, the system captures data privacy consent per DPDPA 2023 (India) and Kenya DPA 2019 (P2-07). Consent is stored per user with timestamp, consent_version, and regulation in the ConsentRecord entity. Navigation: /onboarding/data-privacy-consent.

```mermaid
%% Diagram: Onboard Flow | Journey: J1 | Version: 3
flowchart LR
    subgraph Onboarding["J1 Tenant Onboarding"]
        A(["Create Tenant"]) --> B["Detect Deployment\nPath"]
        B --> C["Identity Setup"]
        C --> D{"Select Provider"}
        D -->|"Path 1"| E1["SAP IAS"]
        D -->|"Path 2"| E2["Keycloak"]
        D -->|"Path 3"| E3["Local Auth\nService"]
        E1 --> F["Test Connection"]
        E2 --> F
        E3 --> F
        F --> G["Saved Identity\nConfig"]
        G --> H["Data Privacy\nConsent"]
        H --> I(["Onboarding\nComplete"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class B,H highlight
    class D decision
```

---

## 3. J1 Auth Flow Using Keycloak (Sequence Diagram)

---
diagram: Keycloak Auth Flow
journey: J1
version: 3
type: sequence
tasks: P1-02
---

### Description

Detailed authentication flow for Path 2 (Keycloak). A user accesses the ITSM Web App, which redirects to the Keycloak Login Page. Keycloak presents login options (Local username/password, Google OIDC, Microsoft OIDC). After credential validation against the appropriate identity backend (Keycloak DB, Google Authentication, or Microsoft Entra ID), Keycloak issues a JWT.

The INL intercepts this JWT before it reaches the CAP backend (ADR-001: "INL intercepts all requests before they reach CAP service handlers"). The INL performs four operations in sequence: validate the token (signature, expiry, issuer check), extract identity claims, map the provider identity to an internal user via RoleMappingConfig lookup, resolve canonical roles and organisation context, and produce a Normalised Token — an internal JWT with the standardised schema (sub, tenant_id, email, roles[], idp_source, display_name, iat, exp).

The Application Backend receives only this normalised token. CDS @restrict annotations enforce canonical roles identically regardless of which IdP originated the request.

```mermaid
%% Diagram: Keycloak Auth Flow | Journey: J1 | Version: 3
sequenceDiagram
    actor User
    participant App as ITSM Web App
    participant KC as Keycloak Login Page
    participant IdPDB as IdP Backend<br/>(KC DB / Google / Entra ID)
    participant INL as Identity Normalisation<br/>Layer
    participant BE as Application Backend<br/>(SAP CAP)

    User->>App: Open Application
    activate App
    App->>KC: Redirect to Login
    deactivate App
    activate KC
    KC->>User: Show Login Options<br/>(Local / Google OIDC / Microsoft OIDC)
    User->>KC: Submit Credentials
    KC->>IdPDB: Validate Credentials
    activate IdPDB
    IdPDB-->>KC: Validation Result
    deactivate IdPDB
    KC-->>INL: Keycloak Issues JWT
    deactivate KC
    activate INL
    INL->>INL: Validate Token<br/>(Signature, Expiry, Issuer)
    INL->>INL: Extract Identity Claims
    INL->>INL: Map Provider to Internal User<br/>(RoleMappingConfig Lookup)
    INL->>INL: Add Organisation and Roles<br/>(Canonical Role Resolution)
    INL->>INL: Create Normalised Token<br/>(Internal JWT)
    INL-->>BE: Normalised Token
    deactivate INL
    activate BE
    BE->>BE: Protected APIs<br/>(CDS @restrict Enforces<br/>Canonical Roles)
    BE-->>User: Return Data
    deactivate BE
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-01 | SAP IAS + XSUAA SSO | 1, 2, 3 |
| P1-02 | Identity Normalisation Layer | 1, 3 |
| P2-06 | Onboarding CLI | 2 |
| P2-07 | Data Privacy Compliance | 2 |
