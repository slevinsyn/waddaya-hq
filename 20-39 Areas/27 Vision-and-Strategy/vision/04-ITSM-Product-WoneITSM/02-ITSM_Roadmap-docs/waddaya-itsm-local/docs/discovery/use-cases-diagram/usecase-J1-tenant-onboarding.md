---
document: Wone-ITSM — J1 Tenant Onboarding Use Case Diagrams
journey: J1
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-01, P1-02, P1-09, P2-06, P2-07, ADR-001, ADR-002
---

# J1 — Tenant Onboarding

> **Canonical roles used:** WaddayaPlatformAdmin, TenantAdmin, EndUser, System
> **External systems:** Identity Provider
> **Related journeys:** J2 (RBAC setup continues in Platform Administration)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J1-A: Onboarding Setup

### Description

Covers the administrative setup phase of tenant onboarding. WaddayaPlatformAdmin creates the tenant record, configures the identity provider connection (path-agnostic — IAS, Keycloak, or Local Auth), detects the deployment path (Path 1 BTP vs Path 2 self-hosted), tests IdP connectivity, seeds default configuration data, and marks onboarding complete. TenantAdmin then takes over to manage role mapping from IdP claims to canonical roles and assign roles to tenant users. This diagram captures all setup actions before any end user logs in.

### Actors

- **WaddayaPlatformAdmin** — creates tenant, configures IdP, detects deployment path, seeds defaults, tests IdP, completes onboarding
- **TenantAdmin** — manages role mapping, assigns roles

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create Tenant | WaddayaPlatformAdmin | /onboarding/tenant-setup | P2-06 |
| 2 | Configure Identity Provider | WaddayaPlatformAdmin | /onboarding/idp-configuration | P1-01, P1-02 |
| 3 | Detect Deployment Path | WaddayaPlatformAdmin | /onboarding/deployment-path | P2-06, ADR-002 |
| 4 | Test IdP Connection | WaddayaPlatformAdmin | /onboarding/idp-configuration | P2-06 |
| 5 | Seed Default Configuration | WaddayaPlatformAdmin | /onboarding/seed-data | P2-06 |
| 6 | Complete Onboarding | WaddayaPlatformAdmin | /onboarding/complete | P2-06 |
| 7 | Manage Role Mapping | TenantAdmin | /onboarding/role-mapping | P1-09 |
| 8 | Assign Roles | TenantAdmin | /admin/roles-permissions/mapping | P1-09 |

```mermaid
%% Diagram: J1-A Onboarding Setup | Journey: J1 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a

    WPA(["WaddayaPlatformAdmin"])
    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Create Tenant"]
        UC2["Configure\nIdentity Provider"]
        UC3["Detect\nDeployment Path"]
        UC4["Test IdP\nConnection"]
        UC5["Seed Default\nConfiguration"]
        UC6["Complete\nOnboarding"]
        UC7["Manage\nRole Mapping"]
        UC8["Assign Roles"]
    end

    ExtIdP{{"Identity Provider"}}

    WPA --> UC1
    WPA --> UC2
    WPA --> UC3
    WPA --> UC4
    WPA --> UC5
    WPA --> UC6
    TA --> UC7
    TA --> UC8

    UC2 -->|"«include»"| UC3
    UC4 --> ExtIdP
```

---

## J1-B: SSO Login Flow

### Description

Covers the end-user authentication flow after tenant onboarding is complete. EndUser initiates login via SSO, which triggers a chain of system processes: token validation against the configured identity provider, extraction of identity claims from the validated token, mapping of those claims to the canonical role model (WaddayaPlatformAdmin / TenantAdmin / Admin / TeamLead / Agent / EndUser), issuance of a normalised JWT token containing canonical roles, and enforcement of access control on every subsequent request. On first login, the system captures data privacy consent (DPDPA 2023 for India, Kenya DPA 2019) before granting application access. This flow is path-agnostic — it works identically regardless of whether the identity provider is IAS, Keycloak, or Local Auth.

### Actors

- **EndUser** — initiates SSO login, provides consent, accesses application
- **System** (inside boundary) — validates token, extracts claims, maps roles, issues normalised token, enforces access control
- **External: Identity Provider** — handles authentication handshake

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Login via SSO | EndUser | /auth/sso | P1-01, P1-02 |
| 2 | Capture Data Privacy Consent | EndUser | /onboarding/data-privacy-consent | P2-07 |
| 3 | Access Application | EndUser | /dashboard/overview | P1-02 |
| 4 | Validate Token | System | — | P1-02 |
| 5 | Extract Identity Claims | System | — | P1-02 |
| 6 | Map Roles to Canonical Model | System | — | P1-02, P1-09 |
| 7 | Issue Normalised Token | System | — | P1-02 |
| 8 | Enforce Access Control | System | — | P1-09 |

```mermaid
%% Diagram: J1-B SSO Login Flow | Journey: J1 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a

    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Login via SSO"]
        UC2["Capture Data\nPrivacy Consent"]
        UC3["Access Application"]
        UC4["Validate Token"]
        UC5["Extract\nIdentity Claims"]
        UC6["Map Roles to\nCanonical Model"]
        UC7["Issue\nNormalised Token"]
        UC8["Enforce\nAccess Control"]
    end

    ExtIdP{{"Identity Provider"}}

    EU --> UC1
    EU --> UC2
    EU --> UC3

    UC1 -->|"«include»"| UC4
    UC4 -->|"«include»"| UC5
    UC5 -->|"«include»"| UC6
    UC6 -->|"«include»"| UC7
    UC7 -->|"«include»"| UC8
    UC4 --> ExtIdP
```

---

## J1 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J1-A: Onboarding Setup | 8 | WaddayaPlatformAdmin, TenantAdmin |
| J1-B: SSO Login Flow | 8 | EndUser, System |
| **Total** | **16** | |
