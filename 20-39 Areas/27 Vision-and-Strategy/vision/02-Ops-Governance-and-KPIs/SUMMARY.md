# Ops Governance & KPI System

Source: `Waddaya_KPI_Sheet.docx` + `Waddaya_Conclusion_Log_and_Documents.pdf` (conclusion log dated 2026-07-05, prepared for Sarthak "BDE / Solution Architect / Ops oversight — MD, transitioning to CEO"). Both files copied in this folder.

## Decisions made
1. **Ownership split:** PM owns project lifecycle end-to-end; SDM (Operations Head) owns steady-state service (incidents, SLAs, change process). **8 estimated hours** is the threshold — above it, work transfers SDM → PM via change order/new SOW.
2. **Cadence redesign:** replaced one shallow weekly call with: daily 15-min service standup (SDM), weekly project sync (PM), and an exceptions-only weekly governance call with a decision log.
3. **12 KPIs adopted** (5 SDM, 5 PM, 2 MD/CEO roll-up) as a pyramid: BASE = utilization & realized rate → MIDDLE = gross margin per SOW/account → TOP = revenue/employee. Targets: **billable utilization ≥70%** (breach at <60% for 2 fortnights), **SLA compliance ≥95%**, **project gross margin ≥40%**. Continuous dashboard visibility + same-day escalation chosen over a punitive breach-only/quarterly review model.
4. **AMS readiness:** this governance moves Waddaya from ~35–40% to ~60–65% full-AMS-ready. Path to ~80%: one quarter of practice with Rai Group (anchor client) + finalized capability matrix + a documented transition methodology (KT/shadow/hypercare).

## Open action items for Sarthak (as of 2026-07-05 — check if still open)
- Sanity-check the 8-hr threshold and 70% utilization target
- Circulate charter/KPI sheet to team
- Extend timesheet discipline to all consultants
- Add SDM role / channel-exclusivity / change-authority clauses to `WS-SOW-RAI-001`
- Fix open items in that SOW: SLA table 8.5(a), withholding tax 5.3, governing law, Rai entity name, "Esilaba" spelling
- Unblock the capability matrix with HR (blocks functional-module breadth beyond ABAP/Basis/FICO)
- Decide on commissioning the AMS transition methodology doc
