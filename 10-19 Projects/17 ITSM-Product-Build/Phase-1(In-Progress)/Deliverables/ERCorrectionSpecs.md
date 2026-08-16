# Wone-ITSM — Corrected ER Diagram Specification v3

**Source of truth:** Data Dictionary v5 (04_ITSM_Data_Dictionary_v5.xlsx)
**Date:** 2026-03-20
**Purpose:** Rebuild all ER diagrams with complete attributes, correct FKs, and correct relationships.

**Reading guide:** Each journey page lists every entity with every attribute exactly as defined in the Data Dictionary v5. Attributes marked `[NEW]` or `[FIX]` were added or modified in v5. Attributes marked `⚠️ CORRECTION` were wrong in the ER v2 and must be fixed. Relationship lines at the end of each section define cardinality using crow's foot notation.

---

## Page 1 — J1: Identity & Authentication Domain

### Tenant
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(255) | name | | No | |
| ENUM(P1,P2,Local) | path | | No | [FIX] — ⚠️ CORRECTION: Missing in ER v2. Required by ADR-002 to identify deployment path. |
| ENUM(Active,Suspended,Deleted) | status | | No | |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### User
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(100) | username | | No | Unique within tenant |
| VARCHAR(255) | email | | No | |
| VARCHAR(255) | display_name | | Yes | [NEW] From IdP claims |
| UUID | tenant_id | FK → Tenant | No | |
| ENUM(IAS,Keycloak,LocalAuth) | idp_source | | No | [FIX] Added LocalAuth |
| TIMESTAMP | created_at | | No | [NEW] |

### Role
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(100) | name | | No | [FIX] Canonical: WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser |
| ENUM(tenant,global) | scope | | No | |
| UUID | tenant_id | FK → Tenant | Yes | [FIX] NULL for global roles (e.g. WaddayaPlatformAdmin) |

### RoleCollection
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(100) | name | | No | |
| VARCHAR(255) | idp_role_ref | | No | |
| UUID | tenant_id | FK → Tenant | No | |

### IdentityProvider
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| ENUM(IAS,Keycloak,LocalAuth) | type | | No | [FIX] Added LocalAuth |
| UUID | tenant_id | FK → Tenant | No | |
| TEXT | metadata_url | | Yes | |
| ENUM(P1,P2,Local) | path | | No | [FIX] Added Local |

### RoleMappingConfig
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | canonical_role | | No | |
| VARCHAR(255) | idp_role_ref | | No | |
| ENUM(P1,P2,Local) | path | | No | [FIX] Added Local |

### TenantIdPConfig
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | idp_id | FK → IdentityProvider | No | |
| TEXT | saml_metadata | | Yes | |
| TEXT | oidc_discovery_url | | Yes | |
| ENUM(P1,P2,Local) | path | | No | [FIX] Added Local |

### ConsentRecord
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | user_id | FK → User | No | |
| UUID | tenant_id | FK → Tenant | No | |
| TIMESTAMP | consented_at | | No | |
| VARCHAR(20) | consent_version | | No | ⚠️ CORRECTION: Missing in ER v2. Legally required for DPDPA. |
| ENUM(DPDPA,KenyaDPA) | regulation | | No | ⚠️ CORRECTION: Missing in ER v2. Identifies which regulation the consent covers. |

### DataRetentionPolicy
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | ⚠️ CORRECTION: ER v2 showed user_id as FK. DD says tenant_id. Retention is per-tenant, not per-user. |
| INTEGER | retention_days | | No | |
| VARCHAR(50) | regulation | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### DSARRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| UUID | user_id | FK → User | No | [NEW] |
| ENUM(Access,Deletion,Rectification,Portability) | request_type | | No | [NEW] |
| ENUM(Received,Processing,Completed,Rejected) | status | | No | [NEW] |
| UUID | service_request_id | FK → ServiceRequest | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | [NEW] |

### J1 Relationships
```
Tenant 1 ──── ∞ User                    (User.tenant_id → Tenant.id)
Tenant 1 ──── ∞ IdentityProvider        (IdentityProvider.tenant_id → Tenant.id)
Tenant 1 ──── ∞ TenantIdPConfig         (TenantIdPConfig.tenant_id → Tenant.id)
Tenant 1 ──── ∞ RoleMappingConfig       (RoleMappingConfig.tenant_id → Tenant.id)
Tenant 1 ──── ∞ RoleCollection          (RoleCollection.tenant_id → Tenant.id)
Tenant 1 ──── ∞ DataRetentionPolicy     (DataRetentionPolicy.tenant_id → Tenant.id)
IdentityProvider 1 ── ∞ TenantIdPConfig (TenantIdPConfig.idp_id → IdentityProvider.id)
RoleCollection 1 ──── ∞ Role            (contains — via join or implicit grouping)
User 1 ──── ∞ ConsentRecord             (ConsentRecord.user_id → User.id)
User 1 ──── ∞ DSARRequest               (DSARRequest.user_id → User.id)
```

---

## Page 2 — J2: Platform Core (RBAC, Billing, Privacy, Tenant Lifecycle)

### Permission
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(100) | entity | | No | |
| ENUM(Create,Read,Update,Delete) | action | | No | |
| UUID | role_id | FK → Role | No | ⚠️ CORRECTION: ER v2 showed tenant_id as FK. DD says role_id. Permissions belong to Roles. |

### RoleMapping
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | user_id | FK → User | No | |
| UUID | role_id | FK → Role | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | assigned_by | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | assigned_at | | No | |

### SecretReference
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| VARCHAR(255) | key | | No | |
| ENUM(BTPCredStore,DockerSecret,EnvFile) | store_type | | No | [FIX] Path-agnostic per ADR-002 |
| TIMESTAMP | last_rotated | | Yes | |
| UUID | tenant_id | FK → Tenant | No | |

### AuditEntry
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | actor | FK → User | No | |
| VARCHAR(100) | action | | No | |
| VARCHAR(255) | target | | No | |
| VARCHAR(50) | idp_source | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| TIMESTAMP | timestamp | | No | |
| VARCHAR(45) | ip_address | | Yes | [NEW] |

### DataCategory
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(100) | name | | No | |
| TEXT | description | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(PII,Sensitive,General) | classification | | No | ⚠️ CORRECTION: Missing in ER v2. Drives retention policy strictness. |

### RetentionSchedule
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | category_id | FK → DataCategory | No | |
| INTEGER | retention_days | | No | |
| VARCHAR(50) | regulation | | No | ⚠️ CORRECTION: Missing in ER v2. |

### PurgeJob
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | schedule_id | FK → RetentionSchedule | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | last_run | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | records_purged | | Yes | [NEW] |
| ENUM(Pending,Running,Complete,Failed) | status | | No | [FIX] |

### Tenant (J2 view — additional fields beyond J1)
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(255) | name | | No | |
| ENUM(P1,P2,Local) | path | | No | [FIX] |
| ENUM(Active,Suspended,Deleted) | status | | No | |
| TIMESTAMP | created_at | | No | |

### TenantConfig
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | rls_schema | | No | RLS schema name for P3-02 |
| UUID | idp_config_ref | FK → TenantIdPConfig | Yes | |
| JSONB | feature_flags | | Yes | Per-tenant feature flag store |

### TenantSuspension
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| TEXT | reason | | No | |
| UUID | suspended_by | FK → User | No | [FIX] |
| TIMESTAMP | suspended_at | | No | |
| TIMESTAMP | lifted_at | | Yes | |

### BillingPlan
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | plan_name | | No | [FIX] |
| DECIMAL(10,2) | price_per_unit | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Monthly,Annual) | billing_cycle | | No | ⚠️ CORRECTION: Missing in ER v2. |

### UsageEvent
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| ENUM(ActiveUser,TicketCreated,SAPSystemConnected) | event_type | | No | [FIX] |
| INTEGER | quantity | | No | |
| TIMESTAMP | recorded_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### Invoice
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | stripe_invoice_id | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| DATE | period_start | | No | ⚠️ CORRECTION: Missing in ER v2. |
| DATE | period_end | | No | ⚠️ CORRECTION: Missing in ER v2. |
| DECIMAL(12,2) | total_amount | | No | |
| ENUM(Draft,Issued,Paid,Failed) | status | | No | [FIX] |

### OverageThreshold
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | billing_plan_id | FK → BillingPlan | No | |
| INTEGER | threshold_units | | No | |
| BOOLEAN | alert_sent | | No | |

### J2 Relationships
```
Role 1 ──── ∞ Permission               (Permission.role_id → Role.id)  ⚠️ CORRECTED FK
User 1 ──── ∞ RoleMapping              (RoleMapping.user_id → User.id)
Role 1 ──── ∞ RoleMapping              (RoleMapping.role_id → Role.id)
User 1 ──── ∞ AuditEntry               (AuditEntry.actor → User.id)
Tenant 1 ──── ∞ BillingPlan            (BillingPlan.tenant_id → Tenant.id)
Tenant 1 ──── ∞ UsageEvent             (UsageEvent.tenant_id → Tenant.id)
Tenant 1 ──── ∞ Invoice                (Invoice.tenant_id → Tenant.id)
Tenant 1 ──── ∞ TenantConfig           (TenantConfig.tenant_id → Tenant.id)
Tenant 1 ──── ∞ TenantSuspension       (TenantSuspension.tenant_id → Tenant.id)
Tenant 1 ──── ∞ SecretReference        (SecretReference.tenant_id → Tenant.id)
DataCategory 1 ──── ∞ RetentionSchedule (RetentionSchedule.category_id → DataCategory.id)
RetentionSchedule 1 ──── ∞ PurgeJob    (PurgeJob.schedule_id → RetentionSchedule.id)
BillingPlan 1 ──── ∞ OverageThreshold  (OverageThreshold.billing_plan_id → BillingPlan.id)
```

---

## Page 3 — J3: Incident & Problem Management

### Ticket
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(255) | title | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | description | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(New,InProgress,Pending,Resolved,Closed) | status | | No | [FIX] |
| ENUM(High,Medium,Low) | urgency | | No | [NEW] |
| ENUM(High,Medium,Low) | impact | | No | [NEW] |
| ENUM(P1,P2,P3,P4) | priority | | No | Calculated from urgency × impact |
| VARCHAR(100) | category | | No | [NEW] |
| VARCHAR(100) | subcategory | | Yes | [NEW] |
| UUID | created_by | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | assigned_group | FK → ResolverGroup | Yes | ⚠️ CORRECTION: Missing in ER v2. Distinct from assigned_to. |
| UUID | assigned_to | FK → User | Yes | [NEW] |
| UUID | ci_id | FK → SAPSystem/BusinessService | Yes | [NEW] Cross-ref to CMDB |
| TEXT | resolution_notes | | Yes | [NEW] |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | resolved_at | | Yes | [NEW] |
| TIMESTAMP | closed_at | | Yes | [NEW] |
| UUID | sla_timer_id | FK → SLATimer | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### Comment
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | ticket_id | FK → Ticket | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. Required for RLS. |
| UUID | author_id | FK → User | No | [NEW] |
| TEXT | body | | No | [NEW] |
| BOOLEAN | internal | | No | [NEW] |
| TIMESTAMP | created_at | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### ChangeLog
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | ticket_id | FK → Ticket | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. Required for RLS. |
| VARCHAR(100) | field_name | | No | [NEW] |
| TEXT | old_value | | Yes | [NEW] |
| TEXT | new_value | | No | [NEW] |
| UUID | changed_by | FK → User | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | changed_at | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### Team
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| VARCHAR(100) | name | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | department_id | FK → Department | No | [NEW] |
| UUID | lead_id | FK → User | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### Department
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| VARCHAR(100) | name | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### Priority
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| ENUM(P1,P2,P3,P4) | level | | No | |
| INTEGER | response_target_hrs | | No | [FIX] |
| INTEGER | resolution_target_hrs | | No | [FIX] |

### ResolverGroup
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | team_id | FK → Team | Yes | [NEW] |
| UUID | escalation_lead | FK → User | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### EscalationRule
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| ENUM(SLABreach,Priority,Manual) | trigger | | No | [FIX] |
| UUID | escalate_to_group | FK → ResolverGroup | No | |
| ENUM(Email,InApp) | notify_channel | | No | |

### ProblemRecord
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(255) | title | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Open,UnderRCA,KnownError,Closed) | status | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| UUID[] | linked_incident_ids | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | ci_id | FK → SAPSystem/BusinessService | Yes | [NEW] |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| — | assigned_to | — | — | ⚠️ CORRECTION: REMOVE. ER v2 showed this field. It does NOT exist in the DD. Phantom attribute. |

### RootCauseAnalysis
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | problem_id | FK → ProblemRecord | No | |
| TEXT | root_cause | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | workaround | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | permanent_fix | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### ClassificationResult
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | ticket_id | FK → Ticket | No | |
| VARCHAR(100) | suggested_category | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(P1,P2,P3,P4) | suggested_priority | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | suggested_group | FK → ResolverGroup | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| FLOAT | confidence | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Accepted,Rejected) | feedback | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(50) | model_version | | No | ⚠️ CORRECTION: Missing in ER v2. |

### J3 Relationships
```
Ticket 1 ──── ∞ Comment                 (Comment.ticket_id → Ticket.id)
Ticket 1 ──── ∞ ChangeLog              (ChangeLog.ticket_id → Ticket.id)
Ticket ∞ ──── 1 ResolverGroup          (Ticket.assigned_group → ResolverGroup.id)
Ticket 1 ──── 0..1 ClassificationResult (ClassificationResult.ticket_id → Ticket.id)
ResolverGroup ∞ ──── 0..1 Team         (ResolverGroup.team_id → Team.id)
Team ∞ ──── 1 Department               (Team.department_id → Department.id)
ProblemRecord 1 ──── 1 RootCauseAnalysis (RootCauseAnalysis.problem_id → ProblemRecord.id)
ProblemRecord ∞ ──── ∞ Ticket          (ProblemRecord.linked_incident_ids contains Ticket.id[])
EscalationRule ∞ ──── 1 ResolverGroup  (EscalationRule.escalate_to_group → ResolverGroup.id)
```

---

## Page 4 — J4: SAP Integration Domain

### SAPDestination
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(RFC,HTTP) | type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | auth_type_id | FK → AuthType | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Cloud,OnPremise) | path | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | host | | No | |
| VARCHAR(3) | client | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(2) | system_number | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### ConnectionTest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | destination_id | FK → SAPDestination | No | |
| TIMESTAMP | tested_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Success,Failure) | result | | No | |
| TEXT | error_message | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | tested_by | FK → User | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### AuthType
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| ENUM(Basic,OAuth2ClientCredentials,X509,PrincipalPropagation) | type | | No | [FIX] |
| UUID | credential_ref | FK → SecretReference | Yes | ⚠️ CORRECTION: Missing in ER v2. Links to J2 SecretReference. |

### SAPEvent
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | destination_id | FK → SAPDestination | No | |
| ENUM(SM21,ST22) | source | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | severity_id | FK → EventSeverity | No | ⚠️ CORRECTION: Missing in ER v2. This FK connects to EventSeverity. |
| VARCHAR(3) | sap_sid | | No | [NEW] |
| VARCHAR(3) | sap_client | | No | [NEW] |
| VARCHAR(20) | transaction_code | | Yes | [NEW] |
| TEXT | message_text | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(500) | dump_preview | | Yes | [NEW] |
| VARCHAR(100) | abap_class | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | occurred_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | ticket_id | FK → Ticket | Yes | ⚠️ CORRECTION: Missing in ER v2. Links to auto-created incident. |
| BOOLEAN | suppressed | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | duplicate_of | FK → SAPEvent (self) | Yes | [NEW] |

### EventSeverity
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| ENUM(Info,Warning,Exception) | level | | No | |
| ENUM(P1,P2,P3,P4) | priority_mapping | | No | ⚠️ CORRECTION: Missing in ER v2. Maps severity to incident priority. |
| ENUM(Production,QA,Development) | landscape_tier | | No | [NEW] |

### SuppressionRule
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| ENUM(Pattern,TCode,Client,CountInWindow) | rule_type | | No | [NEW] |
| VARCHAR(255) | pattern | | Yes | [FIX] |
| VARCHAR(20) | suppress_tcode | | Yes | [NEW] |
| VARCHAR(3) | suppress_client | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | count_threshold | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | window_minutes | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(SM21,ST22,Both) | source | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | reason | | No | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | active | | No | ⚠️ CORRECTION: Missing in ER v2. |

### EventThreshold
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| ENUM(Info,Warning,Exception) | severity_level | | No | ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | max_events_per_window | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | window_minutes | | No | [NEW] |
| BOOLEAN | auto_incident | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Info,Warning,Exception) | escalate_severity | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### SAPNote (Phase 4 — include for completeness)
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| VARCHAR(20) | note_number | | No | |
| VARCHAR(500) | title | | No | |
| TEXT[] | component_list | | No | |
| TEXT | description | | No | |
| VARCHAR(20) | document_type | | No | |
| VARCHAR(500) | portal_url | | Yes | [NEW] |
| VECTOR(384) | embedding | | Yes | pgvector |
| TIMESTAMP | refreshed_at | | No | |

### J4 Relationships
```
SAPDestination 1 ──── ∞ ConnectionTest     (ConnectionTest.destination_id → SAPDestination.id)
SAPDestination 1 ──── ∞ SAPEvent           (SAPEvent.destination_id → SAPDestination.id)
SAPDestination ∞ ──── 1 AuthType           (SAPDestination.auth_type_id → AuthType.id)
AuthType ∞ ──── 0..1 SecretReference       (AuthType.credential_ref → SecretReference.id)
SAPEvent ∞ ──── 1 EventSeverity           (SAPEvent.severity_id → EventSeverity.id)
SAPEvent ∞ ──── 0..1 Ticket               (SAPEvent.ticket_id → Ticket.id)
SAPEvent ∞ ──── 0..1 SAPEvent             (SAPEvent.duplicate_of → SAPEvent.id — self-ref)
Tenant 1 ──── ∞ SuppressionRule           (SuppressionRule.tenant_id → Tenant.id)
Tenant 1 ──── ∞ EventThreshold            (EventThreshold.tenant_id → Tenant.id)
```

---

## Page 5 — J5: SLA & Notification Domain

### SLAPolicy
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | description | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| FLOAT | response_target_hrs | | No | ⚠️ CORRECTION: Missing in ER v2. |
| FLOAT | resolution_target_hrs | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | calendar_ref | FK → FactoryCalendar | No | ⚠️ CORRECTION: Missing in ER v2. Links SLA to business hours. |
| BOOLEAN | active | | No | ⚠️ CORRECTION: Missing in ER v2. |

### SLAPolicyMatrix
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(P1,P2,P3,P4) | priority | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(100) | service_category | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | policy_id | FK → SLAPolicy | No | |

### EscalationThreshold
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | policy_id | FK → SLAPolicy | No | |
| INTEGER | threshold_pct | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(EmailWarning,AutoEscalate,Reassign) | action | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(100) | notify_role | | No | ⚠️ CORRECTION: Missing in ER v2. |

### SLATimer
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | ticket_id | FK → Ticket | No | |
| UUID | policy_id | FK → SLAPolicy | Yes | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | started_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | paused_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | resumed_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | stopped_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| FLOAT | elapsed_business_hours | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | breach_flag | | No | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | business_hours_only | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |

### BreachFlag
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | timer_id | FK → SLATimer | No | |
| ENUM(Response,Resolution) | breach_type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | breached_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | escalation_triggered | | No | ⚠️ CORRECTION: Missing in ER v2. |

### EmailJob
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | template_id | FK → NotificationTemplate | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | recipient | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | subject | | No | ⚠️ CORRECTION: Missing in ER v2. |
| JSONB | payload | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Pending,Sent,Failed,Retrying) | status | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| INTEGER | retry_count | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | queued_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | sent_at | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### NotificationTemplate
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Email,InApp) | channel | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | body_template | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT[] | variables | | No | ⚠️ CORRECTION: Missing in ER v2. |

### FactoryCalendar
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(50) | calendar_id | | No | SAP factory calendar ID |
| VARCHAR(5) | country_code | | No | |
| INTEGER | year | | No | [NEW] |
| DATE[] | public_holidays | | No | |
| TIMESTAMP | cached_at | | No | [NEW] |

### BusinessHours
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | calendar_id | FK → FactoryCalendar | No | |
| ENUM(Mon,Tue,Wed,Thu,Fri,Sat,Sun) | day_of_week | | No | |
| TIME | start_time | | No | |
| TIME | end_time | | No | |
| VARCHAR(50) | timezone | | No | |

### J5 Relationships
```
Ticket 1 ──── 0..1 SLATimer               (SLATimer.ticket_id → Ticket.id)
SLATimer ∞ ──── 0..1 SLAPolicy            (SLATimer.policy_id → SLAPolicy.id)
SLATimer 1 ──── ∞ BreachFlag              (BreachFlag.timer_id → SLATimer.id)
SLAPolicy 1 ──── ∞ SLAPolicyMatrix        (SLAPolicyMatrix.policy_id → SLAPolicy.id)
SLAPolicy 1 ──── ∞ EscalationThreshold    (EscalationThreshold.policy_id → SLAPolicy.id)
SLAPolicy ∞ ──── 1 FactoryCalendar        (SLAPolicy.calendar_ref → FactoryCalendar.id)
FactoryCalendar 1 ──── ∞ BusinessHours    (BusinessHours.calendar_id → FactoryCalendar.id)
NotificationTemplate 1 ──── ∞ EmailJob    (EmailJob.template_id → NotificationTemplate.id)
```

---

## Page 6 — J6: Change Management Domain

### ChangeRecord
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(255) | title | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | description | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Submitted,Approved,Rejected,Implementing,Closed) | status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Normal,Emergency,Standard) | change_type | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Low,Medium,High) | risk_rating | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | requested_by | FK → User | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | reviewed_by | FK → User | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | ci_id | FK → SAPSystem/BusinessService | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TSTZRANGE | implementation_window | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### CABGate
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | change_id | FK → ChangeRecord | No | |
| TIMESTAMP | scheduled_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Approved,Rejected) | outcome | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | cab_notes | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | rejection_reason | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### ImplementationTask
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | change_id | FK → ChangeRecord | No | |
| TEXT | task_description | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Pending,InProgress,Done,Failed) | status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | assigned_to | FK → User | Yes | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### RollbackPlan
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | change_id | FK → ChangeRecord | No | |
| TEXT | steps | | No | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | tr_reverse_required | | No | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | activated | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | activated_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### PIR
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | change_id | FK → ChangeRecord | No | |
| ENUM(Success,Failure,PartialSuccess) | outcome | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | lessons_learned | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | completed_by | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### TransportRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(20) | tr_number | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | change_id | FK → ChangeRecord | No | |
| ENUM(Created,Released,Imported,Failed) | status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(10) | current_system | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | landscape_path_id | FK → SAPLandscapePath | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | last_synced_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### SAPLandscapePath
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | path_name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT[] | steps | | No | ⚠️ CORRECTION: Missing in ER v2. e.g. ["DEV","QAS","PRD"] |
| UUID[] | destination_refs | | No | ⚠️ CORRECTION: Missing in ER v2. |

### J6 Relationships
```
ChangeRecord 1 ──── 0..1 CABGate            (CABGate.change_id → ChangeRecord.id)
ChangeRecord 1 ──── ∞ ImplementationTask    (ImplementationTask.change_id → ChangeRecord.id)
ChangeRecord 1 ──── 0..1 RollbackPlan       (RollbackPlan.change_id → ChangeRecord.id)
ChangeRecord 1 ──── 0..1 PIR                (PIR.change_id → ChangeRecord.id)
ChangeRecord 1 ──── ∞ TransportRequest      (TransportRequest.change_id → ChangeRecord.id)
TransportRequest ∞ ──── 1 SAPLandscapePath  (TransportRequest.landscape_path_id → SAPLandscapePath.id)
```

---

## Page 7 — J7: Service Catalog & Request Management

### ServiceCategory
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | parent_id | FK → ServiceCategory (self) | Yes | ⚠️ CORRECTION: Missing in ER v2. Hierarchical categories. |
| VARCHAR(50) | icon | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | active | | No | ⚠️ CORRECTION: Missing in ER v2. |

### ServiceItem
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | category_id | FK → ServiceCategory | No | |
| UUID | tenant_id | FK → Tenant | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | description | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| JSONB | form_schema | | No | ⚠️ CORRECTION: Missing in ER v2. Dynamic form definition. |
| TEXT[] | visibility_roles | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Manual,Automated,Hybrid) | fulfillment_type | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| BOOLEAN | approval_required | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | workflow_id | FK → FulfillmentWorkflow | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | sla_policy_ref | FK → SLAPolicy | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### FulfillmentWorkflow
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | |
| JSONB | steps | | No | Workflow step definitions |
| VARCHAR(100) | assigned_team | | No | |
| UUID | sla_policy_ref | FK → SLAPolicy | Yes | |

### ApprovalStage
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | request_id | FK → ServiceRequest | No | |
| INTEGER | stage_order | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(100) | approver_role | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | decided_by | FK → User | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Pending,Approved,Rejected) | status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | rejection_reason | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | decided_at | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### ServiceRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | item_id | FK → ServiceItem | No | |
| UUID | requested_by | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Submitted,PendingApproval,Approved,Rejected,InProgress,Completed,Closed) | status | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| JSONB | form_data | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | completed_at | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |

### SAPUserRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | request_id | FK → ServiceRequest | No | |
| VARCHAR(12) | sap_username | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(10) | sap_system_id | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT[] | roles_requested | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Pending,Success,Failed) | bapi_call_status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| JSONB | bapi_response | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### SAPRoleValidation
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | ⚠️ CORRECTION: Entire entity missing from ER v2. |
| UUID | request_id | FK → SAPUserRequest | No | |
| VARCHAR(100) | role_name | | No | |
| BOOLEAN | valid | | No | |
| TIMESTAMP | validated_at | | No | |
| TEXT | error_message | | Yes | |

### HRRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | request_id | FK → ServiceRequest | No | |
| ENUM(Onboarding,Offboarding,Query) | request_type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | joiner_name | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| DATE | start_date | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| JSONB | checklist_status | | No | ⚠️ CORRECTION: Missing in ER v2. |

### FinanceRequest
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | request_id | FK → ServiceRequest | No | |
| ENUM(InvoiceQuery,PayrollQuery) | request_type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(100) | reference_number | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | query_details | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | resolution | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### J7 Relationships
```
ServiceCategory 1 ──── ∞ ServiceItem          (ServiceItem.category_id → ServiceCategory.id)
ServiceCategory ∞ ──── 0..1 ServiceCategory   (ServiceCategory.parent_id → ServiceCategory.id — self-ref)
ServiceItem 1 ──── ∞ ServiceRequest            (ServiceRequest.item_id → ServiceItem.id)
ServiceItem ∞ ──── 1 FulfillmentWorkflow       (ServiceItem.workflow_id → FulfillmentWorkflow.id)
ServiceRequest 1 ──── ∞ ApprovalStage          (ApprovalStage.request_id → ServiceRequest.id)
ServiceRequest 1 ──── 0..1 SAPUserRequest      (SAPUserRequest.request_id → ServiceRequest.id)
ServiceRequest 1 ──── 0..1 HRRequest           (HRRequest.request_id → ServiceRequest.id)
ServiceRequest 1 ──── 0..1 FinanceRequest      (FinanceRequest.request_id → ServiceRequest.id)
SAPUserRequest 1 ──── ∞ SAPRoleValidation      (SAPRoleValidation.request_id → SAPUserRequest.id)
```

---

## Page 8 — J8: Knowledge Management & AI

### KBArticle
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(500) | title | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | body | | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Draft,InReview,Published,Retired) | status | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | category_id | FK → KBCategory | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(KB,KEDB,KB_SAP_NOTE) | document_type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT[] | tags | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | author_id | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | updated_at | | No | ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Pending,Done,Failed) | embedding_status | | No | ⚠️ CORRECTION: Missing in ER v2. |

### KBVersion
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | article_id | FK → KBArticle | No | |
| INTEGER | version_number | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | content_snapshot | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| UUID | created_by | FK → User | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### KBCategory
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(100) | name | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | parent_id | FK → KBCategory (self) | Yes | ⚠️ CORRECTION: Missing in ER v2. Hierarchical. |
| TEXT | description | | Yes | ⚠️ CORRECTION: Missing in ER v2. |

### KBChunk
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | article_id | FK → KBArticle | No | |
| UUID | tenant_id | FK → Tenant | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. Required for RLS. |
| INTEGER | chunk_index | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | chunk_text | | No | ⚠️ CORRECTION: Missing in ER v2. |
| VARCHAR(255) | section_heading | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| VECTOR(384) | embedding | | Yes | [FIX] pgvector — all-MiniLM-L6-v2 (384 dimensions) |
| BOOLEAN | active | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### KEDBEntry
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| VARCHAR(500) | error_signature | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | root_cause_summary | | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | workaround | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | linked_problem_id | FK → ProblemRecord | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | kb_article_id | FK → KBArticle | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| VECTOR(384) | embedding | | Yes | pgvector |
| VARCHAR(10) | document_type | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### FeedbackRecord
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | user_id | FK → User | No | |
| UUID | tenant_id | FK → Tenant | No | [NEW] ⚠️ CORRECTION: Missing in ER v2. Required for RLS. |
| UUID | result_id | | No | ⚠️ CORRECTION: Missing in ER v2. Polymorphic FK. |
| ENUM(KB,KEDB,SAP_NOTE,Classification) | result_type | | No | [FIX] ⚠️ CORRECTION: Missing in ER v2. |
| ENUM(Accepted,Rejected) | feedback | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | notes | | Yes | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### HistoricalTicketEmbedding
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | |
| UUID | tenant_id | FK → Tenant | No | |
| UUID | ticket_id | FK → Ticket | No | |
| VECTOR(384) | embedding | | No | pgvector |
| VARCHAR(100) | category | | No | ⚠️ CORRECTION: Missing in ER v2. |
| UUID | resolver_group_id | FK → ResolverGroup | Yes | [NEW] ⚠️ CORRECTION: Missing in ER v2. |
| TEXT | resolution_summary | | No | ⚠️ CORRECTION: Missing in ER v2. |
| TIMESTAMP | created_at | | No | ⚠️ CORRECTION: Missing in ER v2. |

### J8 Relationships
```
KBCategory 1 ──── ∞ KBArticle               (KBArticle.category_id → KBCategory.id)
KBCategory ∞ ──── 0..1 KBCategory          (KBCategory.parent_id → KBCategory.id — self-ref)
KBArticle 1 ──── ∞ KBVersion               (KBVersion.article_id → KBArticle.id)
KBArticle 1 ──── ∞ KBChunk                 (KBChunk.article_id → KBArticle.id)
KEDBEntry ∞ ──── 0..1 ProblemRecord         (KEDBEntry.linked_problem_id → ProblemRecord.id)
KEDBEntry ∞ ──── 0..1 KBArticle             (KEDBEntry.kb_article_id → KBArticle.id)
User 1 ──── ∞ FeedbackRecord               (FeedbackRecord.user_id → User.id)
Ticket 1 ──── 0..1 HistoricalTicketEmbedding (HistoricalTicketEmbedding.ticket_id → Ticket.id)
```

---

## Page 9 (NEW) — Cross-Cutting: CMDB

**This page is entirely new. ER v2 did not include CMDB entities.**

### SAPSystem
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| VARCHAR(3) | sid | | No | [NEW] |
| VARCHAR(3) | client | | No | [NEW] |
| ENUM(Production,QA,Development) | landscape_tier | | No | [NEW] |
| VARCHAR(255) | host | | No | [NEW] |
| ENUM(S4HANA,ECC,BW,SolMan,Other) | system_type | | No | [NEW] |
| VARCHAR(50) | version | | Yes | [NEW] |
| VARCHAR(20) | kernel_patch_level | | Yes | [NEW] |
| UUID | owner | FK → User | Yes | [NEW] |
| ENUM(Active,Decommissioned) | status | | No | [NEW] |
| UUID | destination_id | FK → SAPDestination | Yes | [NEW] Links to J4 |
| TIMESTAMP | last_discovered_at | | Yes | [NEW] |

### BusinessService
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| VARCHAR(255) | name | | No | [NEW] |
| TEXT | description | | Yes | [NEW] |
| ENUM(Critical,High,Medium,Low) | criticality | | No | [NEW] |
| UUID | owning_team | FK → Team | Yes | [NEW] Links to J3 |
| UUID | sla_policy_ref | FK → SLAPolicy | Yes | [NEW] Links to J5 |

### CIRelationship
| Type | Attribute | Key | Nullable | Notes |
|------|-----------|-----|----------|-------|
| UUID | id | PK | No | [NEW] |
| UUID | tenant_id | FK → Tenant | No | [NEW] |
| ENUM(SAPSystem,BusinessService) | parent_ci_type | | No | [NEW] Polymorphic |
| UUID | parent_ci_id | | No | [NEW] |
| ENUM(SAPSystem,BusinessService) | child_ci_type | | No | [NEW] Polymorphic |
| UUID | child_ci_id | | No | [NEW] |
| ENUM(runs_on,depends_on,feeds_into,transport_path) | relationship_type | | No | [NEW] |

### Cross-Journey FK References (ci_id)
```
Ticket.ci_id           → SAPSystem.id or BusinessService.id     (J3 → CMDB)
ProblemRecord.ci_id    → SAPSystem.id or BusinessService.id     (J3 → CMDB)
ChangeRecord.ci_id     → SAPSystem.id or BusinessService.id     (J6 → CMDB)
SAPSystem.destination_id → SAPDestination.id                     (CMDB → J4)
BusinessService.owning_team → Team.id                            (CMDB → J3)
BusinessService.sla_policy_ref → SLAPolicy.id                   (CMDB → J5)
```

### CMDB Relationships
```
SAPSystem ∞ ──── 0..1 SAPDestination       (SAPSystem.destination_id → SAPDestination.id)
BusinessService ∞ ──── 0..1 Team            (BusinessService.owning_team → Team.id)
BusinessService ∞ ──── 0..1 SLAPolicy       (BusinessService.sla_policy_ref → SLAPolicy.id)
CIRelationship — polymorphic parent/child references to SAPSystem or BusinessService
```

---

## Correction Summary

| Category | Count | Details |
|----------|-------|---------|
| Wrong FKs | 3 | J1 DataRetentionPolicy (user_id→tenant_id), J2 Permission (tenant_id→role_id), J3 ProblemRecord.assigned_to (phantom field — remove) |
| Missing entities | 13 | J2: TenantConfig, TenantSuspension, SecretReference, OverageThreshold. J3: Priority, EscalationRule. J5: FactoryCalendar, BusinessHours. J7: FulfillmentWorkflow, SAPRoleValidation. CMDB: SAPSystem, BusinessService, CIRelationship |
| Missing attributes (pages 1–3) | ~40 | Partially populated — missing 2–5 fields per entity |
| Missing attributes (pages 5–8) | ~150+ | Severely under-populated — most entities show only PK + one FK |
| New page required | 1 | Page 9 — CMDB (Cross-cutting) |
