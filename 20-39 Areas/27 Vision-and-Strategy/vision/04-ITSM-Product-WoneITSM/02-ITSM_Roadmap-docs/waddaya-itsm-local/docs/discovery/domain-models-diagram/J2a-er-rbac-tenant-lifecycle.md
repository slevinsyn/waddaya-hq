---
diagram: RBAC & Tenant Lifecycle
journey: J2
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 9
split: 1 of 2
continuation: J2b-er-billing-privacy.md
---

## Description

This diagram covers the access control and tenant lifecycle portion of the Platform Core domain. It is split from J2b (Billing & Privacy) because the bounded contexts serve different operational concerns.

**Permission** defines what actions a role can perform on which entity. Each permission belongs to a **Role** (not to a tenant directly); the role's own tenant scoping controls visibility. The four CRUD actions (Create, Read, Update, Delete) are the permission atoms. **RoleMapping** is the assignment join between a User and a Role within a tenant, recording who assigned the mapping and when.

**TenantConfig** holds per-tenant operational settings: the RLS schema name used by the PostgreSQL isolation layer, an optional reference to the tenant's IdP configuration, and a JSONB feature flag store for progressive rollout. **TenantSuspension** records suspension events — who suspended the tenant, why, and when (if ever) the suspension was lifted. This is the mechanism behind the Tenant status transition from Active to Suspended.

**SecretReference** is the platform's abstraction over credential storage. On P1, secrets live in the BTP Credential Store; on P2, they are Docker secrets or environment file references. The `store_type` enum is path-agnostic, and `last_rotated` supports rotation auditing.

**AuditEntry** is a tamper-evident log of security-relevant actions. Every entry records the actor, the IdP source at the time of the action, the target entity, the tenant, a timestamp, and the client IP address. On P1 this feeds into the SAP Audit Log Service; on P2 it writes to a local append-only table.

**Entities (9):** Tenant, User, Role, Permission, RoleMapping, TenantConfig, TenantSuspension, SecretReference, AuditEntry.

**Split note:** Billing and data-privacy entities continue in `J2b-er-billing-privacy.md`.

**Cross-journey references:**
- Permission.role_id → Role (J1) — permissions belong to roles
- RoleMapping.user_id → User (J1) — user-role assignment
- SecretReference is consumed by AuthType.credential_ref (J4) — credential storage abstraction
- AuditEntry.actor → User (J1) — audit actor identity

```mermaid
%% Diagram: J2a RBAC & Tenant Lifecycle | Journey: J2 | Version: 3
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
        UUID tenant_id FK
    }
    Role {
        UUID id PK
        VARCHAR name
        ENUM scope "tenant global"
        UUID tenant_id FK
    }
    Permission {
        UUID id PK
        VARCHAR entity
        ENUM action "Create Read Update Delete"
        UUID role_id FK
    }
    RoleMapping {
        UUID id PK
        UUID user_id FK
        UUID role_id FK
        UUID tenant_id FK
        UUID assigned_by FK
        TIMESTAMP assigned_at
    }
    TenantConfig {
        UUID id PK
        UUID tenant_id FK
        VARCHAR rls_schema
        UUID idp_config_ref FK
        JSONB feature_flags
    }
    TenantSuspension {
        UUID id PK
        UUID tenant_id FK
        TEXT reason
        UUID suspended_by FK
        TIMESTAMP suspended_at
        TIMESTAMP lifted_at
    }
    SecretReference {
        UUID id PK
        VARCHAR key
        ENUM store_type "BTPCredStore DockerSecret EnvFile"
        TIMESTAMP last_rotated
        UUID tenant_id FK
    }
    AuditEntry {
        UUID id PK
        UUID actor FK
        VARCHAR action
        VARCHAR target
        VARCHAR idp_source
        UUID tenant_id FK
        TIMESTAMP timestamp
        VARCHAR ip_address
    }

    Role ||--o{ Permission : "grants"
    User ||--o{ RoleMapping : "assigned"
    Role ||--o{ RoleMapping : "mapped"
    User ||--o{ AuditEntry : "performs"
    Tenant ||--o{ TenantConfig : "configures"
    Tenant ||--o{ TenantSuspension : "suspends"
    Tenant ||--o{ SecretReference : "stores"
    Tenant ||--o{ AuditEntry : "scopes"
```
