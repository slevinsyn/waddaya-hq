# Wone-ITSM / waddaya-itsm — Flagship ITSM Product (SAP BTP Marketplace)

Source: `02-ITSM_Roadmap/00_ADR/ADR-001` through `ADR-008` (all March 2026, status "Accepted"), `Phase-0/Technical-Validation-Report.docx`, `Phase-0/Definition-of-Done.docx` — full roadmap docs folder copied here as `02-ITSM_Roadmap-docs/`.

## Architecture decisions (all Accepted)
- **ADR-001 Identity Normalisation Layer:** two customer paths — Path 1 (SAP-native, full BTP tooling IAS/XSUAA, needed for SAP App Center ARC certification) and Path 2 (affordability-driven, Keycloak instead). A normalisation layer makes both token types look the same to the CAP backend, which stays fully IdP-agnostic.
- **ADR-002:** Path 2 infra stack — self-hosted equivalents of BTP services (secrets, audit logging, Cloud Connector for SAP connectivity).
- **ADR-003:** **PostgreSQL** as primary DB (over SAP HANA Cloud) — works as a BTP hyperscaler service (Path 1) and self-hosted on a $10-20/month VPS (Path 2); supports vector similarity search for Knowledge Management.
- **ADR-004:** **React + UI5 shell wrapper** frontend — satisfies SAP Fiori/ARC UX compliance while keeping React dev velocity.
- **ADR-005:** **PostgreSQL Row-Level Security** for multi-tenancy (avoids per-tenant DB instances).
- **ADR-006:** Encryption-at-rest, driven by SAP ARC + AWS FTR requirements.
- **ADR-007:** Disaster recovery strategy with defined RTO/RPO (AWS FTR Reliability pillar).
- **ADR-008:** **Terraform** for IaC (AWS FTR Operational Excellence pillar).

## Validation gate — cleared
Phase 0.5 Technical Validation Report confirmed: SAP ECC connectivity via Cloud Connector → CAP service protected by XSUAA works; CAP-on-BTP → PostgreSQL with tenant-isolated RLS works; XSUAA principal propagation confirmed for Path 1 (Path 2 needed the ADR-001 fix); team can build/debug in CAP framework within sprint cadence.

## Definition of Done (v1.0)
Agreed by Sarthak (Solution Architect), Yash (Backend Dev), Manish (Dev), Shantanu (Dev/Designer). Canonical roles defined (`WaddayaPlatformAdmin`, `TenantAdmin`, etc.); hard rule that no business logic may branch on identity source.

## Codebase locations found
Three ITSM codebases exist on disk: `02-ITSM_Roadmap/waddaya-itsm` and `waddaya-itsm-local`, `07-WorkStation/WADDAYA/Wone-ITSM`, and `untitled folder/waddaya-itsm-main` — the last appears most current/full-featured (keycloak-theme, tenant/platform DB schemas, change/incident/SLA modules), matching the architecture above. Codebases themselves were not copied here (only the planning docs) — they're live projects, not static plan artifacts.

## Open thread
Two earlier sessions ("Gap analysis for ITSM app planning" and "Gap analysis between WONE-ITSM and plan," Feb 2026) assessed build-vs-plan gaps directly, but their transcripts are no longer retrievable server-side — worth re-running that gap check if you want a current build-vs-ADR status.

This is the product referenced as the ITSM differentiator in Phase 1/2 of [../01-Transformation-Roadmap-MASTER](../01-Transformation-Roadmap-MASTER/SUMMARY.md).
