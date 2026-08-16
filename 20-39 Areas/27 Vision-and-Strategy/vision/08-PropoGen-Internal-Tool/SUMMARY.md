# PropoGen — Internal Proposal-Generator Tool

Source: ~19 Claude Code engineering sessions, cwd `07-WorkStation/WADDAYA/PropoGen` (Next.js app, README describes it as "Waddaya's Proposal generator"). **No standalone plan document exists** — this SUMMARY.md is a transcript synthesis; the live codebase itself was not copied here (it's an active project, not a static plan artifact).

## What it is
An internal SaaS tool Waddaya built for itself to run proposals/SOWs/client pipeline.

## Concrete features built (per session titles + one transcript reviewed in full)
- **MSA/SoW automation** (verified end-to-end): "Draft MSA in PropoGen" generates a 13-section boilerplate MSA per client; a "Generate SoW" button on Pipeline cards (Accepted stage) auto-pulls scope/deliverables/milestones/team/pricing from the source proposal into a full SOW editor with PDF export. Deferred: version history, DOCX/PPTX export, AI drafting assistance.
- Service catalog data model, employee-based rate cards, pricing modeler/estimator, project plan design, CRM readiness assessment, hidden-features audit, Rai Group ABAP service proposal generation, sidebar reorg (Workspace/Configuration/Clients).

## Note
These are almost entirely engineering/build sessions rather than strategic planning — the strategic content (pricing model, rate cards, MSA terms) is embedded as product requirements within the build work rather than standalone decisions. Cross-reference [../03-Sales-Pipeline-and-Hiring](../03-Sales-Pipeline-and-Hiring/SUMMARY.md) and [../02-Ops-Governance-and-KPIs](../02-Ops-Governance-and-KPIs/SUMMARY.md) for the actual business terms this tool encodes.
