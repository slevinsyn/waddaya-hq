# Wone-ITSM — Corrected Use Case Diagram Specification v1

**Source of truth:** Task Board v5, Navigation v2, Data Dictionary v5, ADR-001 through ADR-008, P1-09 Canonical Role Model
**Date:** 2026-03-20
**Purpose:** Rebuild all Use Case Diagrams with correct canonical actors, complete use case coverage, and path-agnostic system boundaries.

---

## Canonical Role Model (P1-09 — Single Source of Truth for Actors)

Every actor in every use case diagram MUST be one of these 6 canonical roles or "System" (for automated processes). No other actor names are permitted.

| Canonical Role | Scope | Description |
|----------------|-------|-------------|
| **WaddayaPlatformAdmin** | Global | Waddaya staff. Manages tenants, IdP config, platform secrets, platform audit logs. |
| **TenantAdmin** | Tenant | Customer's admin. Manages roles, service catalog, SLA policies, data privacy, workflows, feature flags, billing. |
| **Admin** | Tenant | Department-level admin. Reviews changes, manages resolver groups, manages notification rules. |
| **TeamLead** | Tenant | Team supervisor. Handles escalations, approves changes (CAB), monitors SLA compliance, reviews analytics. |
| **Agent** | Tenant | Support agent. Works tickets, resolves incidents, creates KB articles, executes implementation tasks. |
| **EndUser** | Tenant | Requester. Creates incidents, submits service requests, browses KB, tracks own tickets, gives consent. |
| **System** | Internal | Automated processes inside the system boundary: polling, SLA timers, embedding pipeline, BullMQ workers, classification engine. NOT an external UML actor — these go inside the system boundary box. |

### Actor Correction Map (ER v2 → Corrected)

| ER v2 Actor Name | ⚠️ Problem | Corrected To |
|------------------|-----------|--------------|
| IT Admin | Not a canonical role | Admin or TenantAdmin (context-dependent) |
| BTP Admin | Path 1–only, not canonical | TenantAdmin or Admin |
| Support Agent | Non-canonical name | Agent |
| Problem Manager | Not a canonical role | Agent or TeamLead (with Problem Management permission) |
| System Admin | Not a canonical role | WaddayaPlatformAdmin or TenantAdmin |
| CAB Board | Not a role — it's a function | TeamLead + Admin (with CAB approval permission) |
| Fulfillment Team | Not a role — it's a function | Agent (with fulfillment assignment) |
| BullMQ Worker | Internal component, not actor | System (inside system boundary) |
| AI System | Internal component, not actor | System (inside system boundary) |
| ITSM Platform | Vague system reference | System (inside system boundary) |
| SAP BTP Service | Path 1–only external system | External System: "Identity Provider" or "SecretService" or "AuditService" (use interface names per ADR-002) |

### Path-Agnostic Rule (ADR-001, ADR-002)

Use case diagrams MUST NOT reference BTP-specific services directly. Use the service interface names:

| ❌ Path 1–Only Name | ✅ Path-Agnostic Name |
|--------------------|----------------------|
| SAP IAS | Identity Provider (via IdentityService) |
| XSUAA | Identity Provider (via IdentityService) |
| BTP Credential Store | SecretService |
| BTP Audit Log Service | AuditService |
| BTP Destination Service | DestinationService |
| Cloud Connector | SAP System (connectivity method is customer-side) |
| Keycloak | Identity Provider (via IdentityService) |

---

## Diagram-Level Conventions

1. **System boundary box** labelled "Wone-ITSM" — all internal processes (BullMQ, SLA engine, embedding pipeline, classification engine) live INSIDE this box.
2. **External actors** (canonical roles) are OUTSIDE the system boundary on the left.
3. **External systems** (SAP System, Identity Provider, SMTP Server) are OUTSIDE the system boundary on the right.
4. **«include»** for mandatory sub-flows (e.g., "Create Incident" «include» "Calculate Priority").
5. **«extend»** for optional/conditional flows (e.g., "Create Incident" «extend» "AI Suggest KB Articles").
6. Each use case must trace to at least one: navigation route, task board ID, or acceptance criterion.

---

## Page 1 — J1: Tenant Onboarding

### Actors
- **WaddayaPlatformAdmin** — creates tenant, configures IdP
- **TenantAdmin** — manages role mapping, assigns role collections
- **EndUser** — logs in via SSO, provides consent
- **External: Identity Provider** — handles authentication (IAS / Keycloak / Local Auth — path-agnostic)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Create Tenant | WaddayaPlatformAdmin | /onboarding/tenant-setup | P2-06 | |
| 2 | Configure Identity Provider | WaddayaPlatformAdmin | /onboarding/idp-configuration | P1-01, P1-02 | Path-agnostic: IAS, Keycloak, or Local Auth |
| 3 | Detect Deployment Path | WaddayaPlatformAdmin | /onboarding/deployment-path | P2-06, ADR-002 | ⚠️ NEW: Missing in v2. Path 1 vs Path 2 detection + validation. |
| 4 | Manage Role Mapping | TenantAdmin | /onboarding/role-mapping | P1-09 | Maps IdP roles → canonical roles via RoleMappingConfig |
| 5 | Assign Roles | TenantAdmin | /admin/roles-permissions/mapping | P1-09 | ⚠️ RENAMED: Was "Assign Role Collections" (XSUAA term). Use path-agnostic "Assign Roles". |
| 6 | Seed Default Configuration | WaddayaPlatformAdmin | /onboarding/seed-data | P2-06 | |
| 7 | Login via SSO | EndUser | /auth/sso | P1-01, P1-02 | ⚠️ CORRECTED: Must show all 3 paths, not just IAS. |
| 8 | Capture Data Privacy Consent | EndUser | /onboarding/data-privacy-consent | P2-07 | ⚠️ NEW: Missing in v2. First-login consent banner. DPDPA + Kenya DPA. |
| 9 | Validate Token | System (inside boundary) | — | P1-02 | «include» from Login via SSO |
| 10 | Extract Identity Claims | System (inside boundary) | — | P1-02 | «include» from Validate Token |
| 11 | Map Roles to Canonical Model | System (inside boundary) | — | P1-02, P1-09 | «include» from Extract Identity Claims |
| 12 | Issue Normalised Token | System (inside boundary) | — | P1-02 | «include» from Map Roles |
| 13 | Enforce Access Control | System (inside boundary) | — | P1-09 | Applied on every subsequent request |
| 14 | Access Application | EndUser | /dashboard/overview | P1-02 | End state after successful auth |
| 15 | Complete Onboarding | WaddayaPlatformAdmin | /onboarding/complete | P2-06 | |
| 16 | Test IdP Connection | WaddayaPlatformAdmin | /onboarding/idp-configuration | P2-06 | ⚠️ NEW: Onboarding CLI validates IdP connectivity. |

### ⚠️ Corrections from v2
- "IT Admin" → split between WaddayaPlatformAdmin (tenant creation, IdP config) and TenantAdmin (role mapping)
- "Configure IAS Tenant" → "Configure Identity Provider" (path-agnostic)
- "Assign Role Collections" → "Assign Roles" (path-agnostic — XSUAA role collections are Path 1 only)
- Added: Detect Deployment Path, Capture Data Privacy Consent, Test IdP Connection
- "SAML or OAuth Handshake" → "Validate Token" (inside system boundary, not a standalone use case)

---

## Page 2 — J2: Platform Administration

### Actors
- **WaddayaPlatformAdmin** — manages tenants, platform config, secrets metadata
- **TenantAdmin** — manages roles, permissions, workflows, service catalog, notifications, data privacy, billing
- **Admin** — views audit logs, manages departmental config
- **EndUser** — triggers auditable actions (passive — their actions generate audit entries)
- **External: SecretService** — provides secrets (BTP Credential Store or encrypted .env.vault per ADR-002)
- **External: AuditService** — receives audit events (BTP Audit Log or PostgreSQL hash-chain per ADR-002)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| **RBAC** | | | | | |
| 1 | Assign Role to User | TenantAdmin | /admin/roles-permissions/mapping | P1-09 | |
| 2 | Manage Permissions | TenantAdmin | /admin/roles-permissions/permissions | P1-09 | |
| 3 | View Role-Permission Matrix | TenantAdmin, Admin | /admin/roles-permissions/role-matrix | P1-09 | |
| 4 | View Role Mapping | TenantAdmin | /admin/roles-permissions/mapping | P1-09 | |
| **Tenant Management** | | | | | |
| 5 | Create Tenant | WaddayaPlatformAdmin | /admin/tenants/create | P2-06 | |
| 6 | View Tenant Details | WaddayaPlatformAdmin | /admin/tenants/:tenantId/details | — | |
| 7 | Configure Tenant Settings | TenantAdmin | /admin/tenants/:tenantId/config | — | |
| 8 | Suspend / Reactivate Tenant | WaddayaPlatformAdmin | /admin/tenants/:tenantId/suspension | P3-02 | |
| 9 | Manage Feature Flags | WaddayaPlatformAdmin, TenantAdmin | /admin/tenants/:tenantId/feature-flags | P2-04, P3-01 | ⚠️ NEW: Missing in v2. Per-tenant feature toggles. |
| **Credential Management** | | | | | |
| 10 | View Secrets Metadata | WaddayaPlatformAdmin | /admin/secrets | P1-11, ADR-002 | ⚠️ CORRECTED: Shows key name, store type, last rotated. Never displays values. Path-agnostic via SecretService interface. |
| 11 | Fetch Secrets at Startup | System (inside boundary) | — | P1-11 | «include» from Application Start. Via SecretService interface. |
| **Audit Logging** | | | | | |
| 12 | View Audit Logs | TenantAdmin, Admin | /admin/audit-logs | P1-12 | |
| 13 | Capture User Action | System (inside boundary) | — | P1-12 | Triggered by any user action. |
| 14 | Create Audit Entry | System (inside boundary) | — | P1-12 | «include» from Capture User Action. Via AuditService interface. |
| **Workflow Administration** | | | | | |
| 15 | Manage Workflows | TenantAdmin | /admin/workflows/list | — | ⚠️ NEW: Missing in v2. Workflow state machine config. |
| 16 | Design Workflow | TenantAdmin | /admin/workflows/:workflowId/designer | — | ⚠️ NEW: States, transitions, guards, actions. |
| **Service Catalog Administration** | | | | | |
| 17 | Manage Service Categories | TenantAdmin | /admin/service-catalog/categories | P1-06 | ⚠️ NEW: Missing in v2. |
| 18 | Manage Service Items | TenantAdmin | /admin/service-catalog/items | P1-06 | ⚠️ NEW: Form schema, visibility rules, fulfillment type config. |
| 19 | Configure Item Workflow | TenantAdmin | /admin/service-catalog/:itemId/workflow-config | P1-06 | ⚠️ NEW: Link service item to fulfillment workflow. |
| 20 | Configure Item SLA Policy | TenantAdmin | /admin/service-catalog/:itemId/sla-policy | P1-06, P2-08 | ⚠️ NEW: |
| **Data Privacy** | | | | | |
| 21 | Manage Retention Policies | TenantAdmin | /admin/data-privacy/retention-policies | P2-07 | ⚠️ NEW: Missing in v2. |
| 22 | View Consent Records | TenantAdmin | /admin/data-privacy/consent-records | P2-07 | ⚠️ NEW: |
| 23 | View Purge History | TenantAdmin | /admin/data-privacy/purge-history | P2-07 | ⚠️ NEW: |
| 24 | Process DSAR Request | TenantAdmin | /admin/data-privacy/dsar-requests | P2-07 | ⚠️ NEW: |
| **Notification Administration** | | | | | |
| 25 | Manage Notification Channels | TenantAdmin | /admin/notifications/channels | P1-10 | ⚠️ NEW: Missing in v2. |
| 26 | Manage Email Templates | TenantAdmin | /admin/notifications/email-templates | P1-10 | ⚠️ NEW: |
| 27 | Configure Notification Rules | TenantAdmin | /admin/notifications/rules | P1-10 | ⚠️ NEW: |
| **Billing** | | | | | |
| 28 | View Billing Plans | TenantAdmin | /admin/billing/plans | P3-04 | |
| 29 | View Usage Events | TenantAdmin | /admin/billing/usage-events | P3-04 | |
| 30 | View Invoices | TenantAdmin | /admin/billing/invoices | P3-04 | |
| **User Management** | | | | | |
| 31 | View Users | TenantAdmin | /admin/users/list | — | |
| 32 | Invite User | TenantAdmin | /admin/users/invite | — | |
| 33 | View User Activity | TenantAdmin | /admin/users/:userId/activity | — | |
| **Integrations** | | | | | |
| 34 | Configure SAP Integration | TenantAdmin | /admin/integrations/sap | P1-04 | |
| 35 | Configure Email Integration | TenantAdmin | /admin/integrations/email | P1-10 | |
| 36 | Manage Webhooks | TenantAdmin | /admin/integrations/webhooks | — | |
| 37 | Manage API Keys | TenantAdmin | /admin/integrations/api-keys | P4-04 | |

### ⚠️ Corrections from v2
- v2 showed only 3 use cases for TenantAdmin (Assign Role, Manage Permission, View Role Mapping) + 3 for ITSM Platform (Fetch/Cache Secrets, Create/Send Audit). The actual J2 scope is 37 use cases across 9 admin sub-domains.
- "SAP BTP Service" external actor → split into "SecretService" and "AuditService" (path-agnostic interface names per ADR-002)
- "ITSM Platform" → "System" (inside boundary)
- Added 25 new use cases covering workflows, service catalog admin, data privacy, notification admin, feature flags, billing, user management, and integrations.

---

## Page 3 — J3: Incident Management

### Actors
- **EndUser** — creates incidents, views KB suggestions, tracks status
- **Agent** — works tickets, resolves incidents, updates status, links to problems/changes/CIs
- **TeamLead** — handles escalations, reassigns, monitors queues
- **External: SAP System** — source of CI data for affected-CIs linking

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Create Incident | EndUser | /incidents/create | P1-05 | |
| 2 | View KB Suggestions | EndUser | /incidents/create (inline) | P1-16 | ⚠️ NEW: Missing in v2. Semantic search during creation. «extend» from Create Incident. |
| 3 | Cancel Ticket (Self-Resolved) | EndUser | /incidents/create (inline) | P1-05 | If KB suggestion solves issue. |
| 4 | View My Incidents | EndUser | /incidents/my-incidents | P1-05 | |
| 5 | Track Incident Status | EndUser | /incidents/:incidentId/details | P1-05 | |
| 6 | Calculate Priority | System (inside boundary) | — | P1-05 | «include» from Create Incident. Auto-calculates from urgency × impact. ⚠️ CORRECTED: v2 showed "Set Priority" as a direct actor use case. |
| 7 | View Incident List | Agent | /incidents/list | P1-05 | |
| 8 | View Incident Details | Agent | /incidents/:incidentId/details | P1-05 | |
| 9 | Update Ticket | Agent | /incidents/:incidentId/details | P1-05 | |
| 10 | Add Comment | Agent, EndUser | /incidents/:incidentId/comments | P1-05 | |
| 11 | Add Attachment | Agent, EndUser | /incidents/:incidentId/attachments | P1-05 | |
| 12 | Resolve Incident | Agent | /incidents/:incidentId/details | P1-05 | |
| 13 | View Incident Timeline | Agent | /incidents/:incidentId/timeline | P1-05 | |
| 14 | View Incident History | Agent | /incidents/:incidentId/history | P1-05 | |
| 15 | View Incident Audit Log | Agent, TenantAdmin | /incidents/:incidentId/audit-log | P1-12 | ⚠️ NEW: Missing in v2. |
| 16 | View AI Suggestions | Agent | /incidents/:incidentId/ai-suggestions | P2-03 | ⚠️ NEW: Auto-classification results, confidence score, accept/reject. |
| 17 | Link to Problem | Agent | /incidents/:incidentId/linked-problems | P1-07 | ⚠️ NEW: Missing in v2. |
| 18 | Link to Change | Agent | /incidents/:incidentId/linked-changes | P1-06 | ⚠️ NEW: Missing in v2. |
| 19 | Link to KB Article | Agent | /incidents/:incidentId/linked-kb | P1-16 | ⚠️ NEW: Missing in v2. |
| 20 | Link to Affected CI | Agent | /incidents/:incidentId/affected-cis | P2-09 | ⚠️ NEW: Missing in v2. CMDB CI lookup. |
| 21 | Perform Bulk Actions | Agent, TeamLead | /incidents/bulk-actions | P1-05 | ⚠️ NEW: Missing in v2. |
| 22 | Escalate Incident | TeamLead | /incidents/escalations | P1-05 | |
| 23 | Reassign Incident | TeamLead | /incidents/:incidentId/details | P1-05 | |
| 24 | View Unassigned Queue | TeamLead | /incidents/unassigned | P1-05 | |
| 25 | View Team Queue | TeamLead | /incidents/queues | P1-05 | |
| 26 | Start SLA Timer | System (inside boundary) | — | P1-05, P2-08 | «include» from Create Incident. |
| 27 | Auto-Classify Ticket | System (inside boundary) | — | P2-03 | «extend» from Create Incident. AI classification. |
| 28 | Auto-Route to Resolver Group | System (inside boundary) | — | P2-03 | «include» from Auto-Classify. |
| 29 | View Activity Stream | Agent | /incidents/:incidentId/activity-stream | P1-05 | |

### ⚠️ Corrections from v2
- "Support Agent" → "Agent"
- "Set Priority" (actor use case) → "Calculate Priority" (system «include», auto from urgency × impact)
- "Track Status" was vague — split into View My Incidents (EndUser) and View Incident Details (Agent)
- Added 15 new use cases: KB suggestions, AI classification, bulk actions, linking (problem, change, KB, CI), audit log, activity stream

---

## Page 4 — J3 (continued): Problem Management

### Actors
- **Agent** — creates problem records, performs RCA, creates KEDB entries
- **TeamLead** — reviews RCA, approves KEDB publication
- **EndUser** — views known errors (read-only via KB search)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Create Problem Record | Agent | /problems/create | P1-07 | |
| 2 | Link Incidents to Problem | Agent | /problems/:problemId/linked-incidents | P1-07 | |
| 3 | Perform Root Cause Analysis | Agent | /problems/:problemId/rca | P1-07 | |
| 4 | Document Workaround | Agent | /problems/:problemId/workarounds | P1-07 | ⚠️ NEW: Missing in v2. |
| 5 | Create KEDB Entry | Agent | /problems/:problemId/known-errors | P1-07, P1-16 | KEDB is a KB category — filters KB by KEDB type. |
| 6 | Link to Affected CI | Agent | /problems/:problemId/affected-cis | P2-09 | ⚠️ NEW: Missing in v2. |
| 7 | View Problem History | Agent | /problems/:problemId/history | P1-07 | ⚠️ NEW: Missing in v2. |
| 8 | View Problem Audit Log | Agent, TenantAdmin | /problems/:problemId/audit-log | P1-12 | ⚠️ NEW: Missing in v2. |
| 9 | Close Problem (Permanent Fix) | Agent, TeamLead | /problems/:problemId/details | P1-07 | P1-07 AC: "Closure requires permanent fix or workaround entry." |
| 10 | View Problem List | Agent, TeamLead | /problems/list | P1-07 | |

### ⚠️ Corrections from v2
- "Problem Manager" → Agent + TeamLead (no Problem Manager canonical role)
- "System Admin" → removed (no use cases on this diagram require WaddayaPlatformAdmin)
- Added: Document Workaround, Link to Affected CI, View Problem History, View Problem Audit Log, Close Problem

---

## Page 5 — J4: SAP Destination Service & Connectivity

### Actors
- **TenantAdmin** — configures destinations, tests connections
- **Admin** — configures destinations for their department's SAP systems
- **External: SAP System** — target of RFC/HTTP calls

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Create Destination | TenantAdmin, Admin | /sap-events/destinations | P1-04 | ⚠️ CORRECTED: "BTP Admin" → TenantAdmin. Path-agnostic — uses DestinationService interface (BTP Destination Service on Path 1, self-managed sap_destinations table on Path 2 per ADR-002). |
| 2 | Configure Authentication | TenantAdmin | /sap-events/destinations | P1-04 | AuthType: Basic, OAuth2, X509, PrincipalPropagation |
| 3 | Test Connection | TenantAdmin, Admin | /sap-events/connection-tests | P1-04 | |
| 4 | Invoke RFC Call | System (inside boundary) | — | P1-04, P1-08 | Application-initiated. Via DestinationService interface. |
| 5 | Resolve Destination | System (inside boundary) | — | P1-04 | «include» from Invoke RFC Call. Runtime resolution from DestinationService. |
| 6 | Log & Monitor Call | System (inside boundary) | — | P1-04 | «include» from Invoke RFC Call. |
| 7 | Store Destination Config | System (inside boundary) | — | P1-04 | «include» from Create Destination. |

### ⚠️ Corrections from v2
- "BTP Admin" → TenantAdmin / Admin
- "Cloud Connector" removed as actor — it's a connectivity method on the customer's side, not a system actor
- "ITSM Application" → System (inside boundary)
- All use cases now path-agnostic via DestinationService interface

---

## Page 6 — J4 (continued): SAP Event Management (SM21/ST22)

### Actors
- **TenantAdmin** — configures suppression rules, thresholds, severity mapping
- **Agent** — views event dashboard, reviews auto-created incidents
- **TeamLead** — monitors event dashboard, reviews escalations
- **External: SAP System** — source of SM21/ST22 log entries

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | View Event Dashboard | Agent, TeamLead | /sap-events/dashboard | P1-08 | |
| 2 | View Event List | Agent | /sap-events/events | P1-08 | |
| 3 | View Event Details | Agent | /sap-events/:eventId/details | P1-08 | |
| 4 | View Event Classification | Agent | /sap-events/:eventId/classification | P1-08 | |
| 5 | View Linked Incident | Agent | /sap-events/:eventId/linked-incident | P1-08 | |
| 6 | Review Auto-Created Incident | Agent | /sap-events/:eventId/linked-incident | P1-08 | |
| 7 | Configure Suppression Rules | TenantAdmin | /sap-events/suppression-rules | P1-08 | ⚠️ NEW: Missing in v2. 4 rule types: Pattern, TCode, Client, CountInWindow. |
| 8 | Configure Event Thresholds | TenantAdmin | /sap-events/thresholds | P1-08 | ⚠️ NEW: Missing in v2. Warning→Exception auto-escalation. |
| 9 | Configure Severity Mapping | TenantAdmin | /sap-events/severity-mapping | P1-08 | ⚠️ NEW: Missing in v2. Default severity by landscape tier (Prod=Exception, QA=Warning, Dev=Info). |
| 10 | View Event History | Agent | /sap-events/:eventId/history | P1-08 | |
| 11 | View Event Audit Log | Agent, TenantAdmin | /sap-events/:eventId/audit-log | P1-12 | |
| 12 | Poll SM21 Logs | System (inside boundary) | — | P1-08 | Scheduled via BullMQ. |
| 13 | Poll ST22 Dumps | System (inside boundary) | — | P1-08 | Scheduled via BullMQ. |
| 14 | Classify Event Severity | System (inside boundary) | — | P1-08 | «include» from Poll. Assigns Info/Warning/Exception. |
| 15 | Apply Suppression Rules | System (inside boundary) | — | P1-08 | «include» from Classify. |
| 16 | Check Event Threshold | System (inside boundary) | — | P1-08 | «include» from Apply Suppression. |
| 17 | Auto-Create Incident | System (inside boundary) | — | P1-08 | «extend» from Check Threshold (when threshold breached). |
| 18 | Detect Duplicate Event | System (inside boundary) | — | P1-08 | «extend» from Classify. Marks duplicate_of FK. |

### ⚠️ Corrections from v2
- "Support Agent" → Agent
- Added TenantAdmin as primary actor for all configuration use cases (suppression, thresholds, severity mapping)
- v2 showed only 2 actor use cases (View Event Dashboard, Review Incident) — corrected to 11
- System processes (poll, classify, suppress, threshold check) remain inside boundary but expanded with duplicate detection

---

## Page 7 — J5: SLA Enforcement & Notification

### Actors
- **TenantAdmin** — configures SLA policies, business hours, escalation thresholds
- **TeamLead** — monitors SLA compliance, receives escalation alerts
- **Agent** — views SLA status on tickets
- **EndUser** — views SLA status on own tickets (limited view)
- **External: SAP System** — source of factory calendar data (P2-05)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| **SLA Policy Configuration** | | | | | |
| 1 | Create/Edit SLA Policy | TenantAdmin | /sla/policies | P2-08 | ⚠️ NEW: Missing in v2. Full SLA Policy Engine. |
| 2 | Configure Policy Matrix | TenantAdmin | /sla/policy-matrix | P2-08 | ⚠️ NEW: Priority × Service Category → SLA Policy lookup. |
| 3 | Configure Escalation Thresholds | TenantAdmin | /sla/escalations | P2-08 | ⚠️ NEW: % thresholds with actions (EmailWarning, AutoEscalate, Reassign). |
| 4 | Configure Business Hours | TenantAdmin | /sla/calendar | P2-05 | ⚠️ NEW: Missing in v2. |
| 5 | Configure Holidays | TenantAdmin | /sla/holidays | P2-05 | ⚠️ NEW: |
| 6 | Simulate SLA | TenantAdmin | /sla/simulation | P2-08 | ⚠️ NEW: What-if simulation before applying policy. |
| **SLA Monitoring** | | | | | |
| 7 | View SLA Timers | Agent, TeamLead | /sla/timers | P1-05 | |
| 8 | View SLA Breaches | TeamLead | /sla/breaches | P1-05, P2-08 | |
| 9 | View Escalation History | TeamLead | /sla/escalations | P1-05 | |
| 10 | View Compliance Dashboard | TenantAdmin, TeamLead | /sla/compliance-dashboard | P2-08 | ⚠️ NEW: Per-tenant SLA compliance %, trend chart, breach log. |
| 11 | View SLA on Ticket | Agent, EndUser | /incidents/:id/sla | P1-05 | |
| **System Processes** | | | | | |
| 12 | Start SLA Timer | System (inside boundary) | — | P1-05 | «include» from Incident Creation. |
| 13 | Resolve SLA Policy | System (inside boundary) | — | P2-08 | «include» from Start Timer. Resolves from policy matrix. |
| 14 | Monitor SLA Timer | System (inside boundary) | — | P1-05 | Continuous BullMQ check. |
| 15 | Pause Timer (Outside Business Hours) | System (inside boundary) | — | P2-05 | «extend» from Monitor. Checks factory calendar. |
| 16 | Detect SLA Breach | System (inside boundary) | — | P1-05 | «extend» from Monitor. |
| 17 | Trigger Escalation | System (inside boundary) | — | P1-05 | «include» from Detect Breach. |
| 18 | Create Email Job | System (inside boundary) | — | P1-10 | «include» from Trigger Escalation. |
| 19 | Send Breach Notification | System (inside boundary) | — | P1-10 | Via BullMQ worker → SMTP. |
| 20 | Fetch Factory Calendar | System (inside boundary) | — | P2-05 | Fetches from SAP system, caches in Redis. |

### ⚠️ Corrections from v2
- v2 had two sparse diagrams (Email Notification + SLA Timer) with 5-6 use cases total. Corrected to 20.
- "BullMQ Worker" removed as external actor — it's System inside boundary
- Added entire SLA Policy Configuration cluster (6 use cases) reflecting P2-08 scope
- Added Compliance Dashboard, Simulation, Business Hours, Holidays, Factory Calendar
- SLA timer now includes pause/resume for business hours (P2-05)

---

## Page 8 — J6: Change Management

### Actors
- **EndUser** — submits change request (RFC)
- **Admin** — reviews change requests
- **TeamLead** — CAB approval, monitors implementation
- **Agent** — executes implementation tasks, manages transport requests
- **External: SAP System** — target of transport request movement

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Submit Change Request (RFC) | EndUser | /changes/create | P1-06 | |
| 2 | View Change List | Agent, Admin, TeamLead | /changes/list | P1-06 | |
| 3 | View Change Calendar | Agent, Admin, TeamLead | /changes/calendar | P1-06 | ⚠️ NEW: Missing in v2. |
| 4 | Review Change Request | Admin | /changes/:changeId/details | P1-06 | |
| 5 | Assess Risk | Admin | /changes/:changeId/risk-assessment | P1-06 | ⚠️ NEW: Missing in v2. |
| 6 | Approve/Reject Change (CAB) | TeamLead, Admin | /changes/:changeId/approval | P1-06 | ⚠️ CORRECTED: "CAB Board" → TeamLead + Admin with CAB permission. |
| 7 | Create Implementation Tasks | Agent | /changes/:changeId/tasks | P1-06 | |
| 8 | Execute Implementation Task | Agent | /changes/:changeId/implementation | P1-06 | |
| 9 | Document Rollback Plan | Agent, Admin | /changes/:changeId/rollback-plan | P1-06 | ⚠️ NEW: Missing in v2. |
| 10 | Execute Rollback | Agent | /changes/:changeId/rollback-plan | P1-06 | |
| 11 | Link Transport Requests | Agent | /changes/:changeId/transport-requests | P2-01 | ⚠️ NEW: Missing in v2. Entire P2-01 task scope. |
| 12 | Trigger TR Movement | System (inside boundary) | — | P2-01 | «include» from Approve Change. Async via BullMQ. |
| 13 | Sync TR Status | System (inside boundary) | — | P2-01 | Polling — syncs TR status back from SAP. |
| 14 | Link to Affected CI | Agent | /changes/:changeId/affected-cis | P2-09 | ⚠️ NEW: Missing in v2. |
| 15 | Link to Incidents | Agent | /changes/:changeId/linked-incidents | P1-06 | ⚠️ NEW: Missing in v2. |
| 16 | Link to Problems | Agent | /changes/:changeId/linked-problems | P1-06 | ⚠️ NEW: Missing in v2. |
| 17 | Conduct Post Implementation Review | Admin, TeamLead | /changes/:changeId/pir | P1-06 | ⚠️ NEW: Missing in v2. |
| 18 | View Change History | Agent | /changes/:changeId/history | P1-06 | |
| 19 | View Change Audit Log | Agent, TenantAdmin | /changes/:changeId/audit-log | P1-12 | ⚠️ NEW: Missing in v2. |
| 20 | Close Change Record | Admin | /changes/:changeId/details | P1-06 | |

### ⚠️ Corrections from v2
- "CAB Board" → TeamLead + Admin
- "Agent/TeamLead" (vague) → split into specific use cases per role
- Added: Risk Assessment, Rollback Plan, TR Linking (P2-01), Affected CIs, PIR, Change Calendar, linking to incidents/problems, audit log

---

## Page 9 — J7: Service Request Management

### Actors
- **EndUser** — browses catalog, submits requests, tracks status
- **TenantAdmin** — configures service catalog (admin side — see J2 page 2)
- **TeamLead** — approves requests
- **Admin** — approves requests
- **Agent** — fulfills requests
- **External: SAP System** — target of user provisioning BAPI calls (P2-02)

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | Browse Service Catalog | EndUser | /service-requests/catalog | P1-06 | |
| 2 | Browse Service Categories | EndUser | /service-requests/catalog/categories | P1-06 | |
| 3 | View Service Item Details | EndUser | /service-requests/catalog/items | P1-06 | |
| 4 | Preview Fulfillment Workflow | EndUser | /service-requests/catalog/:itemId/workflow-preview | P1-06 | ⚠️ NEW: Missing in v2. |
| 5 | Fill Request Form | EndUser | /service-requests/catalog/:itemId/form | P1-06 | Dynamic form from form_schema JSONB. |
| 6 | Review and Submit Request | EndUser | /service-requests/catalog/:itemId/review-and-submit | P1-06 | ⚠️ RENAMED: Was "/submit" — submit is an action, not a page. |
| 7 | Track Request Status | EndUser | /service-requests/:requestId/details | P1-06 | |
| 8 | View My Requests | EndUser | /service-requests/my-requests | P1-06 | |
| 9 | Approve/Reject Request | TeamLead, Admin | /service-requests/approvals | P1-06 | ⚠️ CORRECTED: "Tenant Admin" + "Admin" → TeamLead + Admin. TenantAdmin configures catalog, doesn't approve individual requests. |
| 10 | View Approval Stages | Agent, TeamLead | /service-requests/:requestId/approval-stages | P1-06 | |
| 11 | Fulfill Request | Agent | /service-requests/:requestId/fulfillment | P1-06 | ⚠️ CORRECTED: "Fulfillment Team" → Agent. |
| 12 | Execute Fulfillment Tasks | Agent | /service-requests/:requestId/tasks | P1-06 | SCTASK equivalent. |
| 13 | SAP User Provisioning | System (inside boundary) | /service-requests/:requestId/sap-provisioning | P2-02 | ⚠️ NEW: Missing in v2. Automated BAPI call on approval. |
| 14 | Validate SAP Roles | System (inside boundary) | — | P2-02 | «include» from SAP User Provisioning. Validates against live SAP role list. |
| 15 | Fetch SAP Role List | System (inside boundary) | — | P2-02 | Dynamic role list from SAP system. |
| 16 | Start Approval Workflow | System (inside boundary) | — | P1-06 | «include» from Submit Request (if approval_required). |
| 17 | Start Fulfillment Workflow | System (inside boundary) | — | P1-06 | «include» from Approve (or auto-start if no approval). |
| 18 | View Request History | Agent | /service-requests/:requestId/history | P1-06 | |
| 19 | View Request Audit Log | Agent, TenantAdmin | /service-requests/:requestId/audit-log | P1-12 | |

### ⚠️ Corrections from v2
- "Fulfillment Team" → Agent
- "Tenant Admin" as approver → TeamLead + Admin (TenantAdmin configures catalog, not approve requests)
- Added: Workflow Preview, SAP User Provisioning (P2-02), SAP Role Validation, Fulfillment Tasks, audit log
- "Submit" renamed to "Review and Submit"

---

## Page 10 — J8: Knowledge Management

### Actors
- **Agent** — creates/edits articles, submits for review, manages KEDB
- **TeamLead** — approves and publishes articles
- **TenantAdmin** — manages KB categories, views pipeline status
- **EndUser** — searches KB, provides feedback on articles

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| **Article Lifecycle** | | | | | |
| 1 | Create KB Article | Agent | /knowledge/create | P1-16 | |
| 2 | Edit Article | Agent | /knowledge/:articleId/edit | P1-16 | |
| 3 | View Article Versions | Agent | /knowledge/:articleId/versions | P1-16 | |
| 4 | Submit for Review | Agent | /knowledge/:articleId/edit | P1-16 | Status: Draft → In Review |
| 5 | Approve & Publish | TeamLead | /knowledge/:articleId/edit | P1-16 | Status: In Review → Published |
| 6 | Retire Article | TeamLead, TenantAdmin | /knowledge/:articleId/edit | P1-16 | Status: Published → Retired |
| **Search & Discovery** | | | | | |
| 7 | Search Knowledge Base (Semantic) | EndUser, Agent | /knowledge/search | P1-16 | pgvector semantic search via all-MiniLM-L6-v2. Supports document_type filter (KB, KEDB, SAP Notes). |
| 8 | Browse Articles | EndUser, Agent | /knowledge/articles | P1-16 | |
| 9 | Browse Categories | EndUser, Agent | /knowledge/categories | P1-16 | |
| 10 | View KEDB Entries | Agent | /knowledge/kedb | P1-07, P1-16 | KEDB is a KB category — filtered view. |
| 11 | View Article | EndUser, Agent | /knowledge/:articleId/view | P1-16 | |
| **Feedback** | | | | | |
| 12 | Provide Feedback on Article | EndUser, Agent | /knowledge/:articleId/feedback | P1-16 | ⚠️ NEW: Missing in v2. Accepted/Rejected + notes. |
| **AI / Embedding Pipeline** | | | | | |
| 13 | View Embedding Status | Agent, TenantAdmin | /knowledge/:articleId/embedding-status | P1-16 | ⚠️ NEW: Missing in v2. Chunk count, embedding status, last indexed. |
| 14 | View Pipeline Status | TenantAdmin | /knowledge/pipeline-status | P1-16 | ⚠️ NEW: Missing in v2. Articles pending, failed jobs, total vectors, health. |
| 15 | Chunk Content | System (inside boundary) | — | P1-16 | ⚠️ CORRECTED: Was "AI System" external actor. Now inside boundary. Triggered on article publish. |
| 16 | Generate Embeddings | System (inside boundary) | — | P1-16 | ⚠️ CORRECTED: Same — inside boundary. all-MiniLM-L6-v2 via BullMQ worker. |
| 17 | Store Vectors in pgvector | System (inside boundary) | — | P1-16 | ⚠️ CORRECTED: Same — inside boundary. |
| 18 | Auto-Suggest KEDB on Incident | System (inside boundary) | — | P1-07, P1-16 | «extend» from Incident Creation (J3). Semantic search against KEDB entries. |
| **Admin** | | | | | |
| 19 | Manage KB Categories | TenantAdmin | /knowledge/categories | P1-16 | ⚠️ NEW: Missing in v2. |

### ⚠️ Corrections from v2
- "AI System" removed as external actor — embedding pipeline is entirely inside the system boundary (BullMQ worker, pgvector, all-MiniLM-L6-v2 are all internal components)
- Added TenantAdmin for KB admin (categories, pipeline status)
- Added EndUser for search and feedback
- Added: Feedback, Embedding Status, Pipeline Status, Browse Categories, Manage Categories
- System processes (chunk, embed, store) moved inside system boundary with «include» chains

---

## Cross-Cutting — J-Cross: CMDB (NEW PAGE)

### Actors
- **TenantAdmin** — views CMDB, manages CI types, configures auto-discovery
- **Admin** — views CMDB, manages CIs for their scope
- **Agent** — links CIs to tickets (consumes CMDB from J3, J4, J6)
- **External: SAP System** — source of auto-discovery data

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID | Notes |
|---|----------|----------|-----------|---------|-------|
| 1 | View CI List | TenantAdmin, Admin, Agent | /cmdb/ci-list | P2-09 | |
| 2 | View CI Types | TenantAdmin | /cmdb/ci-types | P2-09 | SAPSystem, BusinessService |
| 3 | View CI Details | TenantAdmin, Admin, Agent | /cmdb/:ciId/details | P2-09 | |
| 4 | View CI Dependencies | TenantAdmin, Admin | /cmdb/:ciId/dependencies | P2-09 | CIRelationship graph. |
| 5 | View CI Linked Tickets | Agent | /cmdb/:ciId/linked-tickets | P2-09 | ⚠️ Reverse lookup: CI → all incidents, changes, problems. |
| 6 | View CI History | TenantAdmin | /cmdb/:ciId/history | P2-09 | |
| 7 | View CI Audit Log | TenantAdmin | /cmdb/:ciId/audit-log | P2-09, P1-12 | |
| 8 | Manage Relationships | TenantAdmin | /cmdb/relationships | P2-09 | |
| 9 | View Service Mapping | TenantAdmin, Admin | /cmdb/service-mapping | P2-09 | BusinessService → SAPSystem dependency map. |
| 10 | Trigger Auto-Discovery | TenantAdmin | /cmdb/auto-discovery | P2-09 | RFC-based discovery on Destination Service connection. |
| 11 | Execute Auto-Discovery | System (inside boundary) | — | P2-09 | Reads SAP system metadata via RFC. |
| 12 | Store Discovered CIs | System (inside boundary) | — | P2-09 | «include» from Execute Auto-Discovery. |

---

## Correction Summary

| Category | Count | Details |
|----------|-------|---------|
| Wrong actor names | 10 | IT Admin, BTP Admin, Support Agent, Problem Manager, System Admin, CAB Board, Fulfillment Team, BullMQ Worker, AI System, ITSM Platform — all replaced with canonical roles or System |
| Path 1–biased use cases | 6 | Configure IAS Tenant, Assign Role Collections, Fetch from BTP Credential Store, Send to BTP Audit Log, BTP Destination config, Cloud Connector routing — all made path-agnostic |
| Missing use cases (added) | ~95 | v2 had ~40 use cases. Corrected spec has ~135. Gap driven by: admin sub-domains (workflows, service catalog, data privacy, notifications), CMDB, SLA policy engine, TR integration, AI/embedding pipeline admin |
| Moved inside system boundary | 5 | BullMQ Worker, AI System, embedding pipeline steps, SLA timer engine, classification engine — all moved from external actor to System inside boundary |
| New pages | 2 | Problem Management (split from J3 for clarity), CMDB (entirely new) |
| Renamed use cases | 4 | Assign Role Collections → Assign Roles, Configure IAS → Configure Identity Provider, Set Priority → Calculate Priority, Submit → Review and Submit |
