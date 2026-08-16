# Wone-ITSM — Corrected Process Diagram Specification v1

**Source of truth:** Task Board v5, Navigation v2, Data Dictionary v5, ADR-001 through ADR-008, P1-09 Canonical Role Model
**Date:** 2026-03-20
**Purpose:** Correct all process diagrams (flowcharts + sequence diagrams) with path-agnostic service names, correct actor labels, missing steps, and logic fixes.

---

## Global Correction Rules (Apply to ALL Pages)

### Rule 1 — Path-Agnostic Service Interface Names (ADR-002)

Every diagram that references a BTP-specific service must be corrected to use the service interface name. The interface name appears in the diagram; a footnote or annotation explains the per-path implementation.

| ❌ Current (Path 1–Only) | ✅ Corrected (Interface Name) | Footnote |
|--------------------------|-------------------------------|----------|
| SAP BTP Credential Store | **SecretService** | Path 1: BTP Credential Store REST API. Path 2: Encrypted `.env.vault` decrypted at startup. |
| SAP Audit Log Service | **AuditService** | Path 1: BTP Audit Log Service via `@sap/audit-logging`. Path 2: PostgreSQL `audit_log` table, insert-only DB user, SHA-256 hash chain. |
| SAP BTP Destination Service | **DestinationService** | Path 1: BTP Destination Service + Cloud Connector. Path 2: Self-managed `sap_destinations` table, credentials via SecretService. |
| Fetch Secrets from BTP Credential Store | **Fetch Secrets via SecretService** | |
| Send to SAP Audit Log Service | **Send via AuditService** | |
| Send Event to SAP Audit Log Service | **Send Event via AuditService** | |
| Fetch Destination from SAP BTP Destination Service | **Resolve Destination via DestinationService** | |

**Affected pages:** 5, 6, 7, 8, 13

### Rule 2 — Canonical Actor Names (P1-09)

| ❌ Current | ✅ Corrected |
|-----------|-------------|
| Admin User | TenantAdmin |
| Problem Manager | Agent / TeamLead |
| Fulfillment Team | Agent |
| Support Agent | Agent |

**Affected pages:** 4, 11, 17

### Rule 3 — Diagram Annotation Convention

Each diagram should include in the bottom-left corner:
- Journey ID (e.g., J2)
- Task ID(s) (e.g., P1-11, P1-12)
- Version (v3 corrected)
- A one-line path note where relevant: "Path-agnostic — see ADR-002 for per-path implementation"

---

## Page 1 — J1 Auth Architecture (Block Diagram)

**Current status:** ✅ Correct. No changes needed.

Shows all 3 identity providers (IAS, Keycloak, Local Auth) → tokens → Identity Normalisation Layer → RBAC Engine → Backend Service.

---

## Page 2 — J1 Onboard Flow

**Current status:** ⚠️ Two missing steps.

### Current Flow
```
Create Tenant → Identity Setup → Select Provider (IAS / Keycloak / Local Auth) → Test Connection → Saved Identity Config
```

### Corrected Flow
```
Create Tenant
    ↓
Detect Deployment Path          ⚠️ NEW STEP
    ↓                           ADR-002, P2-06. Nav: /onboarding/deployment-path
    │                           Path 1 vs Path 2 detection + validation.
    │                           Determines which service implementations are used.
    ↓
Identity Setup
    ↓
Select Provider (IAS / Keycloak / Local Auth)
    ↓
Test Connection
    ↓
Saved Identity Config
    ↓
Data Privacy Consent            ⚠️ NEW STEP
    ↓                           P2-07. Nav: /onboarding/data-privacy-consent
    │                           First-login consent capture. DPDPA 2023 + Kenya DPA.
    │                           Stores ConsentRecord with consent_version + regulation.
    ↓
Onboarding Complete
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Insert "Detect Deployment Path" after "Create Tenant" | ADR-002 established Path 1/Path 2 model. P2-06 acceptance criteria: "CLI detects deployment path from ENV config." Navigation v2 added `/onboarding/deployment-path`. This step determines which service implementations (BTP vs self-hosted) are configured. |
| 2 | Insert "Data Privacy Consent" before "Onboarding Complete" | P2-07 acceptance criteria: "Consent banner displayed at first login; consent stored per user with timestamp." Navigation v2 added `/onboarding/data-privacy-consent`. Data Dictionary v5 defines ConsentRecord with consent_version and regulation fields. |

---

## Page 3 — Auth Flow Using Keycloak (Detailed Flowchart)

**Current status:** ⚠️ INL positioning issue.

### Current Flow (Simplified)
```
User → App → Redirect to Login → Keycloak Login Page → (Local / Google OIDC / Microsoft OIDC)
    → Keycloak Validates User → Generate JWT Access Token
                                        ↓
                                 [INL Column]
                                 Normalize Identity Claims
                                 Map Provider to Internal User
                                 Add Organization and Roles
                                 Create Unified User Object
                                        ↓
                                 Application Backend → Protected APIs → Database
```

### Corrected Flow
```
User → App → Redirect to Login → Keycloak Login Page → (Local / Google OIDC / Microsoft OIDC)
    → Keycloak Database / Google Auth / Microsoft Entra ID (validates)
    → Keycloak Validates User
    → Keycloak Issues JWT                  ⚠️ RENAMED from "Generate JWT Access Token"
            ↓
    [INL receives Keycloak JWT]            ⚠️ REORDERED — INL intercepts BEFORE backend
    → Validate Token (verify signature, expiry, issuer)
    → Extract Identity Claims
    → Map Provider to Internal User (RoleMappingConfig lookup)
    → Add Organization and Roles (canonical role resolution)
    → Create Normalised Token (internal JWT with tenant_id, canonical roles)
            ↓
    → Application Backend receives normalised token
    → Protected APIs (CDS @restrict enforces canonical roles)
    → Application Database
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Reorder: Keycloak issues JWT → INL validates → Backend receives | ADR-001: "INL intercepts all requests before they reach CAP service handlers." P1-02 AC: "INL intercepts all requests before they reach CAP service handlers." The current diagram implies the backend receives the Keycloak JWT directly and then INL processes it separately. The INL is middleware that sits between the IdP JWT and the backend. |
| 2 | Rename "Generate JWT Access Token" → "Keycloak Issues JWT" | Clarifies that Keycloak produces the JWT, and the INL consumes it. "Generate JWT Access Token" is ambiguous about who generates it. |
| 3 | Rename "Create Unified User Object" → "Create Normalised Token" | Matches ADR-001 terminology. The INL outputs a normalised internal token, not a "unified user object." The Data Dictionary defines NormalisedToken (JWT Schema) with sub, tenant_id, email, roles, idp_source, display_name, iat, exp. |
| 4 | Add "Validate Token" as explicit first INL step | P1-02 AC: token must be validated (signature, expiry, issuer check) before claims extraction. Currently implied but not shown. |

---

## Page 4 — J2 Access Control P1-09

**Current status:** ⚠️ Wrong actor name, minimal scope.

### Current Flow
```
Admin User → Login via Identity Provider → Open Admin Console → Assign Role to User → RoleMapping Table → Permissions Activated
```

### Corrected Flow
```
TenantAdmin                                ⚠️ RENAMED from "Admin User"
    ↓
Login via Identity Provider
    ↓
Open Admin Console                         Nav: /admin/roles-permissions
    ↓
Select User
    ↓
Select Canonical Role                      ⚠️ NEW STEP
    │                                      6 canonical roles: WaddayaPlatformAdmin,
    │                                      TenantAdmin, Admin, TeamLead, Agent, EndUser
    ↓
Validate Tenant Scope                      Ensures role assignment is within
    │                                      the admin's tenant boundary (RLS)
    ↓
Save RoleMapping                           RoleMapping table: user_id, role_id,
    │                                      tenant_id, assigned_by, assigned_at
    ↓
Permissions Activated                      CDS @restrict annotations enforce
                                           canonical role on next API request
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "Admin User" → "TenantAdmin" | P1-09 defines canonical roles. "Admin User" is not one of them. Role assignment is a TenantAdmin function. |
| 2 | Add "Select Canonical Role" step | P1-09 AC: "Role-Permission Matrix document written covering all 6 canonical roles." The diagram should show the admin selecting from the canonical role set, not just "Assign Role" generically. |
| 3 | Add "Validate Tenant Scope" step | ADR-005: RLS ensures tenant isolation. A TenantAdmin can only assign roles within their own tenant. This validation step is architecturally significant — without it, the diagram doesn't show the multi-tenancy boundary. |
| 4 | Add "assigned_by" to RoleMapping save | Data Dictionary v5 defines RoleMapping with `assigned_by` (FK → User). The audit trail of who assigned a role is a security requirement. |

---

## Page 5 — J2 Combined Security

**Current status:** ❌ Path 1–biased.

### Current Diagram
```
User → IdP → App → Role Based Access Control → RoleMapping
                  → SAP BTP Credential Store  → Secrets
                  → SAP Audit Log Service     → Audit Logs
```

### Corrected Diagram
```
User → Identity Provider → App → RBAC Engine          → RoleMapping
          (via INL)            → SecretService          → Secrets         ⚠️ RENAMED
                               → AuditService           → Audit Logs     ⚠️ RENAMED

┌─────────────────────────────────────────────────────────────────────┐
│ Path Implementation Note (annotation, not a diagram element)       │
│                                                                     │
│ SecretService:  Path 1 = BTP Credential Store REST API              │
│                 Path 2 = Encrypted .env.vault, decrypted at startup │
│                                                                     │
│ AuditService:   Path 1 = BTP Audit Log Service (@sap/audit-logging) │
│                 Path 2 = PostgreSQL audit_log table, insert-only    │
│                          DB user, SHA-256 hash chain                │
│                                                                     │
│ Identity Provider: Path 1 = SAP IAS + XSUAA                        │
│                    Path 2 = Keycloak                                │
│                    Path 3 = Local Auth Service                      │
└─────────────────────────────────────────────────────────────────────┘
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "SAP BTP Credential Store" → "SecretService" | ADR-002: "The application always calls the interface." SecretService has two implementations. Diagram shows the interface. |
| 2 | "SAP Audit Log Service" → "AuditService" | ADR-002: Same pattern. AuditService has two implementations. |
| 3 | "IdP" → "Identity Provider (via INL)" | Clarify that the IdP token passes through the INL before reaching the app. |
| 4 | Add path implementation annotation | Developers need to know what each interface resolves to per path. A footnote annotation (not a diagram box) preserves path-agnostic diagram while providing implementation context. |

---

## Page 6 — P1-11 Credential Store Integration

**Current status:** ❌ Path 1–biased.

### Current Flow
```
Application Startup → Load Application Config → Fetch Secrets from BTP Credential Store → Decrypt Secrets → Store in Memory Cache → Application Ready
```

### Corrected Flow
```
Application Startup
    ↓
Load Application Config
    ↓
Detect Deployment Path                     ⚠️ NEW STEP
    │                                      Read DEPLOYMENT_PATH env var (P1 or P2)
    ↓
┌─────────────────┐  ┌──────────────────────────┐
│ Path 1           │  │ Path 2                    │     ⚠️ NEW: Decision diamond
│ Call BTP          │  │ Load encrypted .env.vault  │
│ Credential Store  │  │ Decrypt with master key    │
│ REST API          │  │ from OS keyring            │
└────────┬─────────┘  └─────────────┬──────────────┘
         │                          │
         └──────────┬───────────────┘
                    ↓
         Store in Memory Cache
                    ↓
         Application Ready

Title: "P1-11 / ADR-002 — Secrets Loading via SecretService"    ⚠️ RENAMED
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Title: "SAP BTP Credential Store Integration" → "Secrets Loading via SecretService" | Path-agnostic per ADR-002. |
| 2 | Add deployment path detection decision | ADR-002 defines SecretService with two implementations. The application must determine which implementation to use at startup. |
| 3 | Show both paths as parallel branches from decision | ADR-002 Path 2 implementation: "Environment variables loaded from encrypted `.env.vault` file on server, decrypted at startup with a master key stored in OS keyring." This is fundamentally different from the BTP REST API call — both must be shown. |
| 4 | Converge at "Store in Memory Cache" | Both paths produce the same outcome: secrets in memory. The application code after this point is identical regardless of path. This is the core value of the abstraction. |

---

## Page 7 — P1-12 Audit Log Service Integration

**Current status:** ❌ Path 1–biased.

### Current Flow
```
User Action → API Request → Authorization Check → Business Operation → Create Audit Entry → Send to SAP Audit Log Service
```

### Corrected Flow
```
User Action
    ↓
API Request
    ↓
Authorization Check (CDS @restrict)
    ↓
Business Operation
    ↓
Create Audit Entry
    │   Fields: actor, action, target, idp_source,
    │   tenant_id, timestamp, ip_address
    ↓
Send via AuditService                      ⚠️ RENAMED
    │
    ├── Path 1: BTP Audit Log Service      (annotation)
    │   via @sap/audit-logging SDK
    │   Tamper-proof (SAP-managed)
    │
    └── Path 2: PostgreSQL audit_log       (annotation)
        Insert-only DB user
        SHA-256 hash chain (tamper-evident)
        ADR-002: "tamper-evident, not tamper-proof"

Title: "P1-12 / ADR-002 — Audit Logging via AuditService"      ⚠️ RENAMED
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "Send to SAP Audit Log Service" → "Send via AuditService" | Path-agnostic per ADR-002. |
| 2 | Title renamed | Same pattern as page 6. |
| 3 | Add AuditEntry field list | Data Dictionary v5 defines AuditEntry with 8 fields including `ip_address` [NEW in v5] and `idp_source` [FIX in v5]. The diagram should show what gets logged. |
| 4 | Add path annotations | ADR-002 explicitly documents the trade-off: Path 1 is tamper-proof, Path 2 is tamper-evident. This distinction must be visible in the diagram. |

---

## Page 8 — J2 Security & Access Combined Workflow

**Current status:** ❌ Path 1–biased (compounds pages 5-7).

### Current Flow
```
System Start → Initialize Application → Fetch Secrets from SAP BTP Credential Store → Cache Secrets → System Ready
    ├── Left: Admin Login → Open Console → Assign Role → Validate Tenant Scope → Save RoleMapping
    └── Right: User Performs Action → Authorization Check → Execute Business Operation → Create AuditEntry → Send Event to SAP Audit Log Service
```

### Corrections (Apply page 5, 6, 7 corrections to this combined diagram)

| # | Current Label | Corrected Label |
|---|--------------|-----------------|
| 1 | "Fetch Secrets from SAP BTP Credential Store" | "Fetch Secrets via SecretService" |
| 2 | "Send Event to SAP Audit Log Service" | "Send Event via AuditService" |
| 3 | Add path implementation annotation box (same as page 5) | |

**Structural note:** The two-lane split (admin flow left, audit flow right) is a good design choice — keep it. The only changes are the two label renames and the annotation.

---

## Page 9 — J3 Incident Management Process Diagram

**Current status:** ✅ Substantially correct. Minor enhancement opportunities.

### Current Flow (Summary)
```
User Experiences Issue → Create Incident → Auto Classification → Category + Priority
→ Set SLA Timer → Search KEDB/KB → Suggest Articles → User Found Solution?
→ (Yes: Cancel) / (No: Submit → NEW → Assignment Engine → Auto Assign Resolver Group
→ Agent Starts Work → IN PROGRESS → Issue Resolved? → (Yes: RESOLVED → User Confirmation
→ Confirmed: CLOSED / Reopen) / (No: Escalation → TeamLead))
```

### Corrections
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Clarify priority calculation | P1-05 AC: "Priority matrix auto-calculates from Urgency x Impact." Current diagram shows "Category + Priority" as one step. Should be two steps: "Assess Urgency & Impact" → "Calculate Priority (auto from matrix)". Data Dictionary v5 added urgency and impact as separate ENUM fields on Ticket. |
| 2 | Add `assigned_group` vs `assigned_to` distinction | Data Dictionary v5 has both `assigned_group` (FK → ResolverGroup) and `assigned_to` (FK → User) on Ticket. The Assignment Engine assigns to a resolver group first; an individual agent is assigned within the group. Current diagram shows only "Auto Assign Resolver Group" — add "Agent Picks Up / Manual Assign" as a sub-step. |
| 3 | Add audit log step | Every status transition should generate an AuditEntry (via AuditService). Not shown currently. Can be an annotation: "All status transitions logged via AuditService." |

---

## Page 10 — J3 Knowledge/KEDB Auto-Suggest Process Diagram

**Current status:** ⚠️ Logic error on one branch.

### Current Flow
```
User Opens Incident Form → Types Description → Semantic Search Engine → Vector Embedding
→ Match Relevant KB → Found? → (Yes: Suggest KB/KEDB Articles → User Solved Issue?
→ (Yes: Create Known Error Record) / (No: Proceed with Incident Creation))
→ (No: Proceed with Incident Creation)
```

### Corrected Flow
```
User Opens Incident Form
    ↓
User Types Issue Description
    ↓
Semantic Search Engine (pgvector)          ⚠️ SPECIFY: pgvector, not generic
    ↓
Convert Description to Vector Embedding    Model: all-MiniLM-L6-v2 (384 dimensions)
    ↓
Search KB + KEDB + SAP Notes              ⚠️ ADD: document_type filter
    ↓
Match Relevant KB Found?
    ├── No → Proceed with Incident Creation
    └── Yes → Display Suggested KB/KEDB Articles
                    ↓
              User Solved Issue?
                ├── Yes → Incident Cancelled     ⚠️ CORRECTED — was "Create Known Error Record"
                └── No → Proceed with Incident Creation
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | **Remove "Create Known Error Record" from self-resolution branch** | This is the logic error. If a user solved their issue using an existing KB/KEDB article, there is no new known error to create. Known Error Records are created during Problem Management (page 11) after Root Cause Analysis — not during self-service incident resolution. The correct outcome of "User Solved Issue = Yes" is "Incident Cancelled" (the user no longer needs to create a ticket). |
| 2 | "Semantic Search Engine" → specify "pgvector" | ADR-003: pgvector is the chosen vector search engine. "Semantic Search Engine" is generic. |
| 3 | Add model specification | P1-16 task description specifies all-MiniLM-L6-v2. Important for developers implementing the embedding step. |
| 4 | "Match Relevant KB" → "Search KB + KEDB + SAP Notes" | P1-16 AC: "Supports document_type filter (KB, KEDB, SAP Notes)." The search covers three document types, not just KB articles. |

---

## Page 11 — J3 Problem Management Process Diagram

**Current status:** ⚠️ Non-canonical actor name.

### Current Flow
```
Multiple Incidents Detected → Pattern Analysis → Repeated Issue → Create Problem Record
→ Assign Problem Manager → Root Cause Analysis → Deep Investigation → Root Cause Found?
→ (Yes: Document Root Cause → Create Known Error Record → Create KEDB Article
→ Link Problem to Incidents → Implement Fix → Close Problem Record)
→ (No: loop back to Deep Investigation)
```

### Corrected Flow
```
Multiple Incidents Detected (same category/subcategory/CI)
    ↓
Pattern Analysis
    ↓
Repeated Issue Confirmed
    ↓
Create Problem Record
    │   Fields: title, status=Open, linked_incident_ids, ci_id
    ↓
Assign to Agent / TeamLead                 ⚠️ RENAMED from "Assign Problem Manager"
    ↓
Root Cause Analysis
    ↓
Deep Investigation
    ↓
Root Cause Found?
    ├── No → Continue Investigation (loop)
    └── Yes ↓
            Document Root Cause            RootCauseAnalysis entity:
                ↓                          root_cause, workaround, permanent_fix
            Create Known Error Record      KEDBEntry entity:
                ↓                          error_signature, root_cause_summary,
            Create KEDB Article            workaround, linked_problem_id, kb_article_id
                ↓
            Link Problem to Incidents      Update linked_incident_ids
                ↓
            Implement Permanent Fix
                ↓
            Update Status = Closed         P1-07 AC: "Closure requires permanent fix
                ↓                          or workaround entry"
            Close Problem Record
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "Assign Problem Manager" → "Assign to Agent / TeamLead" | "Problem Manager" is not a canonical role (P1-09). Problem management is performed by Agents and TeamLeads with appropriate permissions. |
| 2 | Add entity field references | Data Dictionary v5 defines ProblemRecord (7 fields), RootCauseAnalysis (6 fields), KEDBEntry (10 fields). Key fields annotated to show what gets written at each step. |
| 3 | Add closure prerequisite | P1-07 AC: "Closure requires permanent fix or workaround entry." This is a guard condition on the Close step. |

---

## Page 12 — J4 SAP Event Management (SM21/ST22)

**Current status:** ✅ Correct. One minor enhancement.

### Current Flow
```
Scheduler Trigger → Poll SM21/ST22 → Fetch Entries → Classify Severity (Info/Warning/Exception)
→ Check Suppression Rules → (Suppressed: Ignore) / (Allowed: Check Threshold
→ (Below: Store SAPEvent) / (Breached: Create Incident → Notify Dashboard → Store SAPEvent))
→ End Process
```

### Enhancement (Optional, Not Blocking)
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Add "Check Duplicate" step between Classify and Suppress | Data Dictionary v5 added `duplicate_of` (UUID, FK → SAPEvent self-reference) on SAPEvent entity. If the same event (matching sap_sid + transaction_code + message pattern) was already processed, mark as duplicate and skip further processing. |
| 2 | Add severity mapping annotation | P1-08 v5 added per-tenant severity defaults by landscape tier: Production=Exception, QA=Warning, Dev=Informational. The "Classify Severity" step should note this lookup. |

---

## Page 13 — J4 Destination Service Integration (RFC)

**Current status:** ❌ Path 1–biased.

### Current Flow
```
User/UI Application → CAP Backend → Fetch Destination from SAP BTP Destination Service
→ Get OAuth Token / Service Binding → Destination Type? → (On-Premise: SAP Cloud Connector)
/ (Cloud System: Direct HTTPS) → Call RFC/OData in SAP System → Response → Return to UI
```

### Corrected Flow
```
User / UI Application
    ↓
CAP Backend Service
    ↓
Resolve Destination via DestinationService     ⚠️ RENAMED
    │
    ├── Path 1: BTP Destination Service        (annotation)
    │   Get OAuth Token / Service Binding
    │
    └── Path 2: Query sap_destinations table   (annotation)
        Resolve credentials via SecretService
    ↓
Get Authentication Credentials                 ⚠️ RENAMED (path-agnostic)
    ↓
Connectivity Method?                           ⚠️ EXPANDED decision diamond
    │
    ├── Cloud System
    │   Direct HTTPS Call to SAP Cloud System
    │
    ├── On-Premise via Cloud Connector         Path 1 or Path 2 (standalone)
    │   Route through Cloud Connector
    │
    ├── On-Premise via VPN / Direct IP         ⚠️ NEW PATH — Path 2 only
    │   Direct connection via customer VPN      ADR-002: 3 connectivity options
    │
    └── Via SAP Integration Suite              ⚠️ NEW PATH — Path 2 only
        Route through PI/PO or Integration Suite APIs
    ↓
Call RFC / OData Service in SAP System
    ↓
Receive Response
    ↓
Return Data to UI

Title: "J4 / P1-04 / ADR-002 — SAP Connectivity via DestinationService"    ⚠️ RENAMED
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "Fetch Destination from SAP BTP Destination Service" → "Resolve Destination via DestinationService" | ADR-002: Path 2 uses a self-managed `sap_destinations` PostgreSQL table, not BTP. |
| 2 | "Get OAuth Token / Service Binding" → "Get Authentication Credentials" | Path-agnostic. Path 1 uses OAuth/service binding. Path 2 resolves credentials from SecretService. |
| 3 | Expand connectivity decision from 2 to 4 options | ADR-002 defines three Path 2 connectivity options: Direct IP/VPN, Cloud Connector standalone, SAP Integration Suite. Current diagram only shows Cloud Connector and Direct HTTPS. |
| 4 | Title renamed | Path-agnostic. References both the task ID and the ADR. |

---

## Page 14 — J5 SLA Breach + Email Notification (BullMQ)

**Current status:** ✅ Correct. No changes needed.

### Current Flow
```
SLA Breach Detected → Set Breach Flag → Trigger Escalation Rule → Create Email Job
→ BullMQ Worker → Load Notification Template → Generate Email Content
→ Send Email Notification → Notify Team Lead / Manager
```

Matches P1-05, P1-10. BullMQ correctly shown as an internal processing step, not an external actor.

---

## Page 15 — J5 SLA Timer Process Diagram

**Current status:** ✅ Correct for Phase 1. Annotate Phase 2 enrichment.

### Current Flow
```
Incident Created → Priority Assigned → Start SLA Timer → Store in DB
→ SLA Breach Detected? → (No: Continue Monitoring) / (Yes: Set Breach Flag
→ Trigger Escalation Rule → Notify Resolver Group / Team Lead
→ Update Ticket Priority or Assignment)
```

### Enhancement (For Phase 2 Enrichment — P2-05, P2-08)
| # | Change | When | Rationale |
|---|--------|------|-----------|
| 1 | Add "Resolve SLA Policy" step after "Priority Assigned" | P2-08 | SLA Policy Engine: policy auto-resolved from priority × service category matrix (SLAPolicyMatrix lookup). Replace hardcoded timer with configurable policy. |
| 2 | Add "Check Business Hours" decision before "Continue Monitoring" | P2-05 | Factory calendar check: timer pauses outside business hours, on public holidays. Resumes when business hours start. |
| 3 | Add "Fetch Factory Calendar" sub-step | P2-05 | Factory calendar fetched from SAP system via DestinationService, cached in Redis. BusinessHours entity defines per-day start/end times and timezone. |

**Note:** These are Phase 2 additions. The current Phase 1 diagram is correct for its scope. Mark the diagram as "Phase 1 — enriched by P2-05 and P2-08 in Phase 2."

---

## Page 16 — J6 Normal Change Management

**Current status:** ✅ Correct for Phase 1. Annotate Phase 2 enrichments.

### Current Flow
```
End User Submits RFC → Change Record Created → Admin Review → Valid?
→ (No: Reject) / (Yes: Schedule CAB Review → CAB Meeting → CAB Decision
→ (Reject) / (Approve: Plan Implementation → Create Implementation Tasks → Execute Change))
```

### Enhancements (For Phase 2 — P2-01, P2-09)
| # | Change | When | Rationale |
|---|--------|------|-----------|
| 1 | Add "Link Transport Requests" step after "Create Change Record" | P2-01 | P2-01 AC: "Change ticket has Linked Transport Requests multi-select field." |
| 2 | Add "Trigger TR Movement" step after CAB Approval | P2-01 | P2-01 AC: "Approval event triggers TR movement RFC call via async BullMQ queue." |
| 3 | Add "Link Affected CIs" step on Change Record | P2-09 | Navigation v2: `/changes/:changeId/affected-cis`. Data Dictionary: ChangeRecord.ci_id. |
| 4 | Add "Conduct PIR" step after Execute Change | P1-06 | Navigation v2: `/changes/:changeId/pir`. PIR entity defined in Data Dictionary with outcome, lessons_learned, completed_by. |
| 5 | Add "Document Rollback Plan" step during Plan Implementation | P1-06 | Navigation v2: `/changes/:changeId/rollback-plan`. RollbackPlan entity: steps, tr_reverse_required, activated. |

**Note:** Items 4 and 5 are arguably Phase 1 scope (P1-06 defines PIR and rollback plan). Consider adding them now rather than deferring.

---

## Page 17 — J7 Service Request

**Current status:** ⚠️ Non-canonical actor name. Otherwise correct.

### Current Flow
```
End User Opens Service Catalog → Browse Categories → Select Item → Fill Form → Submit
→ Approval Required? → (No: Start Fulfillment) / (Yes: Approval Workflow
→ Approved? → (No: Reject) / (Yes: Start Fulfillment))
→ Assign Tasks to Fulfillment Team → Execute → Deliver → Close
```

### Corrections
| # | Change | Rationale |
|---|--------|-----------|
| 1 | "Assign Tasks to Fulfillment Team" → "Assign Tasks to Agent" | "Fulfillment Team" is not a canonical role (P1-09). Fulfillment is performed by Agents assigned to the request. |
| 2 | Add "SAP Provisioning" decision branch (for Phase 2) | P2-02: After approval, if the service item is an SAP User Request, trigger SAP BAPI call. Decision: "SAP Provisioning Required?" → (Yes: Call SAP BAPI → Validate Roles → Provision) / (No: Manual Fulfillment). |
| 3 | Add "Preview Workflow" step before Submit | Navigation v2: `/service-requests/catalog/:itemId/workflow-preview`. EndUser can preview the fulfillment workflow before submitting. |

---

## Page 18 — J8 Knowledge Management Process Diagram ⭐ NEW IN V3

**Current status:** ⚠️ Good addition, needs moderate corrections.

### Current Flow (Two Parallel Columns)

**Left Column — Article Lifecycle:**
```
Agent Creates Article → Draft → Submit for Review → Approved?
→ (No: back to Draft) / (Yes: Published → Available for Search
+ Trigger Embedding Pipeline → Split into Chunks → Generate Embeddings → Store in Vector DB)
→ Retired
```

**Right Column — Search Flow:**
```
User Search Query → Convert to Embedding → Similarity Search → Retrieve Relevant Chunks
→ Return Results + Suggestions → Match with KEDB Entries → Suggest Known Errors / Solutions
```

### Corrected Flow

**Left Column — Article Lifecycle:**
```
Agent Creates Article
    ↓
Draft
    ↓
Submit for Review
    ↓
Approved? (by TeamLead)                    ⚠️ ADD: Approver actor
    ├── No → Return to Draft (with feedback)
    └── Yes ↓
            Published
            ├── Available for Search
            └── Trigger Embedding Pipeline (async via BullMQ)
                    ↓
                Split into Chunks           KBChunk entity: chunk_index,
                    ↓                       chunk_text, section_heading
                Generate Embeddings         Model: all-MiniLM-L6-v2 (384 dim)
                    ↓
                Update embedding_status     ⚠️ NEW STEP
                    │                       Pending → Done (or Failed)
                    ├── Success → Store in pgvector     ⚠️ RENAMED from "Vector DB"
                    └── Failed → Mark Failed            ⚠️ NEW: Error path
                         (visible on /knowledge/pipeline-status)
    ↓
Retired (by TeamLead/TenantAdmin)
    │   Article no longer searchable.
    │   Existing embeddings deactivated (KBChunk.active = false).
```

**Right Column — Search Flow:**
```
User Search Query
    ↓
Convert Query to Embedding                 Model: all-MiniLM-L6-v2 (384 dim)
    ↓
Similarity Search (pgvector)               ⚠️ RENAMED from generic "Similarity Search"
    │                                      Searches KBChunk.embedding
    │                                      Filter by: document_type           ⚠️ NEW
    │                                      (KB, KEDB, SAP_NOTE per P1-16)
    ↓
Retrieve Relevant Chunks
    ↓
Return Results + Suggestions
    ↓
Match with KEDB Entries
    ↓
Suggest Known Errors / Solutions
```

**Connecting Line (MISSING — must add):**
```
Left: "Store in pgvector" ─────────────────→ Right: "Similarity Search"
                                              (dotted arrow with label:
                                               "vectors available for search")
```

### Correction Details
| # | Change | Rationale |
|---|--------|-----------|
| 1 | Add approver actor to "Approved?" decision | Use Case Spec: TeamLead approves articles. Currently ambiguous. |
| 2 | "Store in Vector DB" → "Store in pgvector" | ADR-003: "pgvector stores vectors alongside relational data in the same PostgreSQL instance." Calling it "Vector DB" implies a separate service (Pinecone, Weaviate) which was explicitly rejected. |
| 3 | Add "Update embedding_status" step with success/failure paths | Data Dictionary v5: KBArticle.embedding_status ENUM(Pending, Done, Failed). Navigation v2: `/knowledge/pipeline-status` shows articles pending, failed jobs, total vectors. The failed path must be visible. |
| 4 | Add document_type filter on search | P1-16 AC: semantic search "Supports document_type filter (KB, KEDB, SAP Notes)." The search is not just KB articles — it covers three document types. |
| 5 | Connect the two columns | The left column produces vectors, the right column consumes them. Without a connecting line, the diagram doesn't explain *why* the embedding pipeline exists. A dotted arrow from "Store in pgvector" to "Similarity Search" with label "vectors available for search" closes the loop. |
| 6 | Add embedding model specification | P1-16 task description: all-MiniLM-L6-v2 producing 384-dimension vectors. Developers need this to implement both the embed and search steps with the same model. |
| 7 | Add retirement behaviour | When an article is retired, its chunks should be deactivated (KBChunk.active = false per Data Dictionary). This prevents retired content from appearing in search results. |

---

## Page 19 — Master Diagram

**Current status:** ✅ Correct. No changes needed.

Comprehensive system overview showing all journeys interconnected. Correctly shows three auth paths, consent capture, canonical role model, embedding pipeline, SLA policy engine with business calendar, and SAP event classification pipeline. Suitable for kickoffs and stakeholder presentations.

**One label note:** "Phase 2" label at bottom — confirm this is intentional scope marker.

---

## Page 20 — Module Interconnection

**Current status:** ✅ Correct. No changes needed.

Shows Incident ↔ Problem ↔ KEDB ↔ Knowledge Base ↔ Service Request ↔ Change ↔ CMDB. Accurate cross-module reference diagram.

---

## Correction Summary

| Category | Count | Pages |
|----------|-------|-------|
| Path 1–biased labels (BTP service names) | 7 labels across 5 pages | 5, 6, 7, 8, 13 |
| Non-canonical actor names | 3 | 4, 11, 17 |
| Missing process steps | 6 | 2 (×2), 4 (×2), 10 (×1), 18 (×1) |
| Logic errors | 1 | 10 ("Create Known Error" on wrong branch) |
| Structural issues | 2 | 3 (INL ordering), 18 (disconnected columns) |
| Naming corrections | 4 | 13 (title), 6 (title), 7 (title), 18 ("Vector DB" → "pgvector") |
| Enhancement annotations (Phase 2) | 8 | 9 (×3), 12 (×2), 15 (×3) |

### Priority Order for Corrections

**Fix now (blocking — these are wrong):**
1. Pages 5, 6, 7, 8, 13 — Path 1 bias label corrections (all the same root cause — 15 minutes of label editing)
2. Page 10 — Remove "Create Known Error Record" from self-resolution branch (logic error)
3. Page 3 — Reorder INL to intercept before backend (structural correctness)

**Fix before developer handoff:**
4. Page 18 — Connect the two columns, rename "Vector DB" → "pgvector", add failed embedding path, add approver
5. Pages 4, 11, 17 — Canonical actor name corrections
6. Page 2 — Add deployment path detection and consent capture steps

**Fix when entering Phase 2:**
7. Pages 15, 16 — SLA policy engine enrichment (P2-05, P2-08) and Change Management enrichments (P2-01, P2-09)
8. Page 17 — SAP Provisioning branch (P2-02)
9. Page 12 — Duplicate detection step
