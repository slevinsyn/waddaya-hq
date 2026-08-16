# ITSM Data Dictionary — Overview (v5)

This document summarises the data dictionary split across per-journey CSV files.
Each CSV renders natively in GitHub with search, sort, and sticky headers.


## File Index

| File | Journey | Entities | Attributes | Phase Range |
|------|---------|----------|------------|-------------|
| [J1-data-dictionary.csv](./J1-data-dictionary.csv) | J1 — Tenant Onboarding | 10 | 58 | P1 – P2 |
| [J2-data-dictionary.csv](./J2-data-dictionary.csv) | J2 — Platform Admin | 14 | 75 | P1 – P3 |
| [J3-data-dictionary.csv](./J3-data-dictionary.csv) | J3 — Incident Lifecycle | 11 | 77 | P1 – P2 |
| [J4-data-dictionary.csv](./J4-data-dictionary.csv) | J4 — SAP Error Surfacing | 8 | 64 | P1 – P4 |
| [J5-data-dictionary.csv](./J5-data-dictionary.csv) | J5 — SLA Enforcement | 9 | 62 | P1 – P2 |
| [J6-data-dictionary.csv](./J6-data-dictionary.csv) | J6 — Change Management | 7 | 50 | P1 – P2 |
| [J7-data-dictionary.csv](./J7-data-dictionary.csv) | J7 — Service Request | 9 | 64 | P1 – P3 |
| [J8-data-dictionary.csv](./J8-data-dictionary.csv) | J8 — Knowledge Management | 7 | 58 | P1 – P2 |
| [Cross-data-dictionary.csv](./Cross-data-dictionary.csv) | Cross — CMDB & Shared Entities | 3 | 27 | P2 |


## Legend

| Marker | Meaning |
|--------|---------|
| `NEW` | Entity or attribute added in v5 |
| `FIX` | Attribute modified, description updated, or data type corrected in v5 |
| `REMOVED / REDESIGNED` | Entity removed as DB table or fundamentally restructured |
| *(blank)* | Unchanged from v4 |


## Change Log (v4 → v5)

| # | Change Type | Entity | Journey | What Changed | Rationale |
|---|-------------|--------|---------|--------------|-----------|
| 1 | NEW ENTITY | DSARRequest | J1 | Added Data Subject Access Request entity for DPDPA 2023 / Kenya DPA compliance. Was listed in journey map (P2-07) but missing from data dictionary. | P2-07 journey map lists DSARRequest as a required entity. DSAR workflow via Service Catalog is a P2-07 acceptance criterion. |
| 2 | NEW ENTITY | Comment | J3 | Ticket comment entity for agent/end-user communication on tickets. Internal flag controls visibility. | P1-03 defines Comments as a core entity. Missing from original data dictionary. |
| 3 | NEW ENTITY | ChangeLog | J3 | Field-level change tracking for tickets, change records, and problem records. User-visible activity history. | P1-03 defines ChangeLogs as a core entity. Distinct from AuditEntry (security events). Missing from original. |
| 4 | NEW ENTITY | Team | J3 | Team entity linked to Department. ResolverGroup references Team. | P1-03 defines Teams. @restrict: Agent sees team-level tickets. Required for authorization boundary. |
| 5 | NEW ENTITY | Department | J3 | Department entity. Authorization boundary: TeamLead sees department-level tickets. | P1-03 defines Departments. P1-05 @restrict: TeamLead sees department. |
| 6 | NEW ENTITY | SAPSystem | Cross | CMDB Configuration Item for SAP systems. SID, client, tier, version, auto-discovery via RFC. | P2-09 CMDB. Referenced by Ticket.ci_id, ChangeRecord.ci_id, ProblemRecord.ci_id. |
| 7 | NEW ENTITY | BusinessService | Cross | CMDB CI for business services. Criticality, owning team, SLA policy reference. | P2-09 CMDB. Impact analysis: SAP system down → affected business services. |
| 8 | NEW ENTITY | CIRelationship | Cross | CMDB relationship mapping. runs_on, depends_on, feeds_into, transport_path types. | P2-09 CMDB. Transport path relationships consumed by P2-01. |
| 9 | REDESIGNED | NormalisedToken | J1 | Changed from persisted DB table to JWT claims schema documentation. Token is ephemeral per ADR-001. | INL issues JWT at runtime — never persisted. Storing every token would create massive write volume with no purpose. |
| 10 | FIX | Role.tenant_id | J1 | Changed nullable from No to Yes. Description says "null for global roles" but nullable was marked No — contradiction. | WaddayaPlatformAdmin is a global role not scoped to any tenant. |
| 11 | FIX | Ticket | J3 | Added 9 missing attributes: urgency, impact, category, subcategory, assigned_to, ci_id, resolution_notes, resolved_at, closed_at. Added Pending to status ENUM. | P1-05 defines Urgency×Impact priority matrix, auto-classification, individual assignment, resolution notes. SLA pause requires Pending status. SLA reporting needs resolved_at/closed_at. |
| 12 | FIX | SAPEvent | J4 | Added 5 missing attributes: sap_sid, sap_client, transaction_code, dump_preview, duplicate_of. | P1-08: ticket contains SID, client, T-code, error message, dump preview. Duplicate detection prevents same dump creating second ticket. |
| 13 | FIX | SuppressionRule | J4 | Added rule_type ENUM and 4 suppression mechanism fields. Pattern made nullable (only used for regex type). | P1-08 defines 4 suppression types: by T-code, by client, by error regex, by count-in-window. Original entity only supported regex. |
| 14 | FIX | KBChunk | J8 | Added tenant_id (required for RLS) and section_heading (per P1-16 explicit schema spec). | P1-16 schema: "id, article_id, tenant_id, chunk_text, chunk_index, section_heading, embedding." Both were missing. |
| 15 | FIX | KEDBEntry | J8 | Added root_cause_summary field. | P1-16: KEDB has "linked_problems, root_cause_summary, workaround." root_cause_summary was missing. |
| 16 | FIX | ServiceItem | J7 | Added visibility_roles, fulfillment_type, sla_policy_ref, description. | P1-06 v4 update explicitly added these fields. Original data dictionary missed the v4 additions. |
| 17 | FIX | Priority | J3 | Added deprecation note on response_target_hrs and resolution_target_hrs. | P2-08 SLAPolicy replaces Priority as SLA target source. Without deprecation note, two competing sources of truth exist. |
| 18 | NOTE | ChangeRecord.change_type | J6 | ENUM includes Normal, Emergency, Standard but only Normal is Phase 1 scope. | Final Review sheet confirms Emergency/Standard deferred to Phase 2. Noted to prevent developer scope creep. |
