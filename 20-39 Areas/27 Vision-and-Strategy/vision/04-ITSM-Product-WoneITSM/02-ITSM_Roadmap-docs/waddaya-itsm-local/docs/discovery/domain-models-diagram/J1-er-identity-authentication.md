---
diagram: Identity & Authentication Domain
journey: J1
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 10
---

## Description

The Identity & Authentication domain governs how tenants, users, and identity providers are onboarded and connected. A **Tenant** is the top-level isolation boundary; every data record in the platform is scoped to a tenant. Each tenant has a `path` attribute (P1, P2, or Local) that determines which identity provider stack is active.

**User** records are created when an external identity is first seen via SSO. The `idp_source` field records whether the user authenticated through SAP IAS, Keycloak, or the local development auth stub. Users may hold one or more **Role** assignments via the J2 RBAC model; the canonical role names are WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, and EndUser. Roles with `scope = global` have a NULL `tenant_id` and apply platform-wide.

**IdentityProvider** stores the IdP configuration per tenant. **TenantIdPConfig** links a tenant to its IdP and holds SAML metadata or OIDC discovery URLs. **RoleMappingConfig** maps IdP-issued role claims to canonical platform roles, while **RoleCollection** groups IdP role references for bulk assignment.

Privacy entities live here because they are user-centric. **ConsentRecord** captures per-regulation consent (DPDPA or Kenya DPA), including the consent form version for legal traceability. **DataRetentionPolicy** defines how long tenant data is retained, scoped per-tenant and tagged by regulation. **DSARRequest** handles Data Subject Access Requests and optionally links to a J7 ServiceRequest for workflow fulfilment.

**Entities (10):** Tenant, User, Role, RoleCollection, IdentityProvider, TenantIdPConfig, RoleMappingConfig, ConsentRecord, DataRetentionPolicy, DSARRequest.

**Cross-journey references:**
- DSARRequest.service_request_id → ServiceRequest (J7) — DSAR fulfilment via service catalog
- Role is consumed by J2 Permission and RoleMapping

```mermaid
%% Diagram: J1 Identity & Authentication Domain | Journey: J1 | Version: 3
erDiagram
    Tenant {
        UUID id PK
        VARCHAR name
        ENUM path "P1 P2 Local"
        ENUM status "Active Suspended Deleted"
        TIMESTAMP created_at
    }
    User {
        UUID id PK
        VARCHAR username
        VARCHAR email
        VARCHAR display_name
        UUID tenant_id FK
        ENUM idp_source "IAS Keycloak LocalAuth"
        TIMESTAMP created_at
    }
    Role {
        UUID id PK
        VARCHAR name "Canonical role name"
        ENUM scope "tenant global"
        UUID tenant_id FK "NULL for global roles"
    }
    RoleCollection {
        UUID id PK
        VARCHAR name
        VARCHAR idp_role_ref
        UUID tenant_id FK
    }
    IdentityProvider {
        UUID id PK
        ENUM type "IAS Keycloak LocalAuth"
        UUID tenant_id FK
        TEXT metadata_url
        ENUM path "P1 P2 Local"
    }
    TenantIdPConfig {
        UUID id PK
        UUID tenant_id FK
        UUID idp_id FK
        TEXT saml_metadata
        TEXT oidc_discovery_url
        ENUM path "P1 P2 Local"
    }
    RoleMappingConfig {
        UUID id PK
        UUID tenant_id FK
        VARCHAR canonical_role
        VARCHAR idp_role_ref
        ENUM path "P1 P2 Local"
    }
    ConsentRecord {
        UUID id PK
        UUID user_id FK
        UUID tenant_id FK
        TIMESTAMP consented_at
        VARCHAR consent_version
        ENUM regulation "DPDPA KenyaDPA"
    }
    DataRetentionPolicy {
        UUID id PK
        UUID tenant_id FK
        INTEGER retention_days
        VARCHAR regulation
        TIMESTAMP created_at
    }
    DSARRequest {
        UUID id PK
        UUID tenant_id FK
        UUID user_id FK
        ENUM request_type "Access Deletion Rectification Portability"
        ENUM status "Received Processing Completed Rejected"
        UUID service_request_id FK "Optional link to J7"
        TIMESTAMP completed_at
        TIMESTAMP created_at
    }

    Tenant ||--o{ User : "has"
    Tenant ||--o{ IdentityProvider : "configures"
    Tenant ||--o{ TenantIdPConfig : "configures"
    Tenant ||--o{ RoleMappingConfig : "defines"
    Tenant ||--o{ RoleCollection : "defines"
    Tenant ||--o{ DataRetentionPolicy : "governs"
    IdentityProvider ||--o{ TenantIdPConfig : "referenced by"
    RoleCollection ||--o{ Role : "contains"
    User ||--o{ ConsentRecord : "provides"
    User ||--o{ DSARRequest : "raises"
```
