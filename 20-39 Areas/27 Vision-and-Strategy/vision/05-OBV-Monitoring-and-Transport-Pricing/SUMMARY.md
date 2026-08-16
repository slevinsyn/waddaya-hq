# OBV — SAP Monitoring Tool & Transport Management Add-On (Pricing Decision)

Source: Claude Code session "AWS readiness for OBV tool" (`local_3838e916-11e9-4f08-a1b7-502da3a9c8c7`), cwd `untitled folder`, last active 2026-08-14. **No standalone document exists for this plan** — this SUMMARY.md is the only record; it is a direct transcript synthesis, not a copied file.

OBV is Waddaya's own SAP system-health monitoring exporter (ABAP job → S3 → poller pattern; ships with two working Grafana dashboards), already in production.

## 1. Auto-incident creation from OBV alerts
Investigation found the plumbing largely already exists in `waddaya-itsm-main` (`MonitoringSource`/`MonitoringAlert` tables, a Prometheus poller, an `IngestAlert` action that auto-spawns incidents). Gaps: no alerting rules configured yet in OBV's bundled Prometheus; poll path hardcodes `autocreateincident: false` (one-line fix vs. the push path). **Recommendation:** ship as an opt-in "SAP Health Monitoring" add-on tier rather than bundling free, to validate willingness-to-pay before hardening multi-tenant maturity.

## 2. New Transport Management module — pricing decision (open)
Sarthak proposed **₹6L/year flat** for a 4-system (PRD/QAS/DEV/Sandbox) landscape, based on competitor quotes of $25,000–$65,000/year (Rev-Trac, ActiveControl/Basis Technologies, RealTech SmartChange — three separate, non-affiliated vendors). Analysis: ₹6L (~$6,800–$7,200) is 72–89% below competitor pricing.

**Recommendation given:** don't flatten to one number — use the existing STARTER/PROFESSIONAL/ENTERPRISE tier schema already in the codebase (e.g. ₹4-5L simple landscape, ₹7-8L higher-support tier), price **per SAP landscape/month** (matching category norm and the existing `TenantModule` entitlement model), and price early customers lower until the RFC-free (S3/poller-based) v1 architecture is proven across more than one landscape.

Two competitor pricing/feature-matrix workbooks were built during this session (Rev-Trac/ActiveControl/SmartChange matrix + Waddaya OBV readiness-check sheet) — caveated as best-effort from public marketing pages, not verified/exhaustive. Ask Sarthak if these were saved separately; they were not located as standalone files during this scan.

## 3. Engineering scoping
v1 Transport Management module assessed as reusable: existing Change Management conflict-engine + OBV's S3/poller pattern (avoids costly SAP RFC/BAPI SDK integration) — "one new entity + one new ABAP extract report + extending conflict engine to object-level," not a from-scratch module.

Feeds the same AWS Partner Network / case-study motion referenced in Phase 3 of [../01-Transformation-Roadmap-MASTER](../01-Transformation-Roadmap-MASTER/SUMMARY.md).
