# SAP Conversions Service Capability Plan
## Waddaya Solution — From Zero to Billable Practice

**Version:** 1.0 | **Date:** March 2026 | **Owner:** MD / Solution Architect
**Framework:** SAP Activate Methodology + McKinsey Capability Building Model
**Status:** DRAFT FOR REVIEW

---

## Executive Summary

Waddaya Solution has a credible and fundable path to launching an SAP Conversions practice (Brownfield, Greenfield, Bluefield) within 12–18 months. The immediate edge is clear: **your existing ABAP and BASIS strength maps directly to the most labour-intensive and highest-risk parts of any S/4HANA conversion** — custom code remediation and technical migration. You already have 4+ ECC clients as an anchor pipeline. The investment needed to reach the first billable project is ₹8–14L — well within your stated budget.

This plan follows the **SAP Activate Methodology** (SAP's official framework, used across Deloitte, Accenture, IBM Global Services) and uses **McKinsey's Capability Build Model** (Build → Borrow → Buy) to sequence the practice development.

> **Strategic call:** Start Brownfield. It is the least functional-heavy, most technically demanding conversion type — exactly your current strengths. Use it to fund and build towards Bluefield and eventually Greenfield.

---

## 1. The Three Conversion Types — What You're Building

### 1.1 Brownfield (System Conversion)

| Attribute | Detail |
|---|---|
| **What it is** | In-place migration: existing ECC system converted to S/4HANA |
| **Data** | All historical data retained |
| **Config** | Existing config, customisations, and Z-code carried over |
| **Key tool** | SUM (Software Update Manager) — BASIS-owned |
| **Main risk** | Custom code incompatibility (ABAP-owned) |
| **Functional load** | LOW-MEDIUM — primarily testing existing processes |
| **Timeline** | 6–12 months for mid-size |
| **Waddaya fit** | ⭐⭐⭐⭐⭐ HIGHEST — your strengths cover 70% of the work |

### 1.2 Bluefield (Selective Data Transition)

| Attribute | Detail |
|---|---|
| **What it is** | Hybrid: selective migration of data + process redesign where needed |
| **Data** | Selective — keep what matters, clean the rest |
| **Config** | Mix of carried-over and reimplemented config |
| **Key tool** | SAP LTMC / LTMOM, SNP CrystalBridge, or similar |
| **Main risk** | Data mapping complexity, functional scoping |
| **Functional load** | HIGH — process decisions needed on every object |
| **Timeline** | 9–18 months |
| **Waddaya fit** | ⭐⭐⭐ MEDIUM — build this after Brownfield |

### 1.3 Greenfield (New Implementation)

| Attribute | Detail |
|---|---|
| **What it is** | Fresh S/4HANA implementation, no legacy migration |
| **Data** | Only master data + opening balances migrated |
| **Config** | Built from scratch using SAP Best Practices |
| **Key tool** | SAP Model Company, Rapid Deployment Solutions |
| **Main risk** | Full functional scope — all modules in play |
| **Functional load** | VERY HIGH — needs deep FICO, SD, MM, PP etc. |
| **Timeline** | 12–24 months |
| **Waddaya fit** | ⭐⭐ LOW-MEDIUM — build this last, after team and partner ecosystem matures |

---

## 2. Waddaya Strength–Gap Map

```mermaid
quadrantChart
    title Skill Readiness vs Conversion Demand
    x-axis Low Readiness --> High Readiness
    y-axis Low Demand in Conversions --> High Demand
    quadrant-1 Build Fast (Critical Gap)
    quadrant-2 Your Core Advantage
    quadrant-3 Defer or Partner
    quadrant-4 Low Priority Now
    BASIS / SUM Execution: [0.85, 0.90]
    ABAP Custom Code Remediation: [0.80, 0.88]
    SD Functional Testing: [0.72, 0.65]
    MM Functional Testing: [0.72, 0.60]
    FICO Conversion: [0.30, 0.80]
    Data Migration (LTMC): [0.25, 0.75]
    S4HANA Functional Config: [0.20, 0.70]
    Project Management: [0.45, 0.55]
```

### Gap Summary

| Area | Current State | Required for Brownfield | Action |
|---|---|---|---|
| BASIS / SUM | Strong | ✅ Core | Certify 2 resources in S/4HANA |
| ABAP Custom Code | Strong | ✅ Core | Train on ATC, ADT, simplification DB |
| SD Testing | Strong | ✅ Sufficient | Build test scripts/checklists |
| MM Testing | Strong | ✅ Sufficient | Build test scripts/checklists |
| FICO Testing | Average | ⚠️ Needs uplift | 1 FICO-focused training + sub-contract fallback |
| Data Migration | Weak | ⚠️ Brownfield: low risk | Partner for Bluefield/Greenfield |
| S/4HANA Functional Config | None | ❌ Not needed for Brownfield | Defer to Phase 3 |
| Conversion Project Management | None | ⚠️ Build it | Internal PM + SAP Activate training |

---

## 3. Strategic Entry Point — The Brownfield Wedge

> *Based on SAP's own industry data: **44% of ECC-to-S/4HANA conversions use Brownfield** and 42% use Bluefield. Greenfield is only 14%. Your first 4 clients are most likely Brownfield candidates.*

Brownfield is structurally biased towards technical excellence over functional depth. Here's why Waddaya should enter here:

- **SUM (Software Update Manager)** is BASIS territory — you own it
- **Custom code remediation** (the single biggest risk and cost in Brownfield) is pure ABAP work — you own it
- **Functional involvement** is primarily UAT validation of existing processes — your SD/MM team can cover it
- **FICO involvement** in Brownfield is lower than Greenfield — mostly validation, not rebuild
- **Client trust already exists** — your 4+ ECC clients know you; a Brownfield pitch is a natural upsell from your current BASIS/ABAP support relationship

The **entry wedge pitch to existing clients:**
> *"Your SAP support contract with us already covers BASIS and ABAP. We can now extend that relationship to manage your full S/4HANA migration — at lower risk than bringing in a new SI who doesn't know your landscape."*

---

## 4. Three-Phase Build Roadmap

```mermaid
gantt
    title Waddaya SAP Conversions Practice — 18-Month Build
    dateFormat  YYYY-MM
    section Phase 1: Foundation
    SAP PartnerEdge Registration          :p1a, 2026-04, 6w
    S4HANA Certifications (BASIS x2)      :p1b, 2026-04, 12w
    S4HANA Certifications (ABAP x2)       :p1c, 2026-05, 10w
    SAP Readiness Check on 4 ECC Clients  :p1d, 2026-05, 6w
    Build Pre-Sales Deck & SOW Templates  :p1e, 2026-06, 4w
    section Phase 2: Capability Build
    Shadow/Sub-contract on 1 ext project  :p2a, 2026-07, 14w
    FICO Conversion Training (1 resource) :p2b, 2026-07, 10w
    Build Waddaya Brownfield Runbook      :p2c, 2026-08, 8w
    ABAP ATC / Custom Code Toolkit Setup  :p2d, 2026-07, 6w
    First Internal Sandbox Brownfield     :p2e, 2026-09, 8w
    section Phase 3: First Revenue
    Pitch & SOW — Client #1 (Brownfield)  :p3a, 2026-11, 4w
    Project Kick-off                      :p3b, 2026-12, 2w
    Brownfield Execution — Client #1      :p3c, 2027-01, 20w
    Pitch Client #2 + #3                  :p3d, 2027-02, 6w
```

---

## 5. Phase Detail

### Phase 1: Foundation (Months 1–3) | Budget: ₹3–5L

**Goal:** Get certified, get registered as SAP partner, assess your 4 ECC clients.

#### Step 1.1 — SAP PartnerEdge Registration (Service Track)

| Field | Detail |
|---|---|
| **Actor** | MD + one designated Partner Manager |
| **Action** | Register under SAP PartnerEdge Service engagement model |
| **Input** | Company profile, consultant roster, certification plan |
| **Output** | SAP Partner ID, access to SAP learning portal, use of SAP partner logo |
| **Tool** | https://www.sap.com/partners/partner-program.html |
| **Cost** | Free entry via SAP PartnerEdge Ecosystem; upgrades available later |
| **Timeline** | 3–6 months approval process |
| **Decision point** | IF rejected due to headcount → register as SAP Ecosystem partner (no minimum) first, then upgrade |
| **Done when** | Partner ID issued, PartnerEdge portal access confirmed |

> **Note:** SAP PartnerEdge Sell track recommends 25+ employees — you are borderline at 16–30. Start with the **Service** track which has no hard minimum. Upgrade to Sell later once you have 2+ certified conversions delivered.

#### Step 1.2 — Core Certifications

| Resource | Certification | Cost (India) | Timeline |
|---|---|---|---|
| BASIS Lead (1 person) | C_TS413 — SAP S/4HANA System Conversion | ₹60K–₹80K | 3 months |
| BASIS Support (1 person) | C_TADM_22 — SAP S/4HANA Technical Operations | ₹50K–₹70K | 2–3 months |
| ABAP Lead (1 person) | C_ATC_12 — ABAP Test Cockpit / Custom Code | ₹40K–₹60K | 2 months |
| Functional Lead (1 person) | C_TS462 — SAP S/4HANA SD or C_TS450 MM | ₹50K–₹70K | 2–3 months |
| **Total** | | **₹2L–₹2.8L** | |

> Prioritise the BASIS conversion cert first — it's your entry proof for client conversations. The rest can be staggered.

#### Step 1.3 — SAP Readiness Check on Existing ECC Clients

This is the **most important revenue-generating activity in Phase 1**. Run a SAP Readiness Check on each of your 4+ ECC clients. It is a free SAP tool that:
- Identifies custom code at risk
- Flags simplification items
- Estimates conversion effort
- Produces a client-deliverable report

| Step | Actor | Action | Output |
|---|---|---|---|
| 1 | BASIS Consultant | Install and run SAP Readiness Check (transaction /SDF/RC_START_CHECK) on client system | Raw results export |
| 2 | ABAP Lead | Analyse custom code findings from ATC | Custom code risk score |
| 3 | MD | Wrap results into a 4-page Assessment Report per client | Paid or complimentary deliverable |
| 4 | MD | Present findings and propose Brownfield conversion SOW | Meeting → proposal |

> **Monetisation option:** Charge ₹50K–₹1.5L per client for this as a formal "S/4HANA Readiness Assessment" — recoverable even before you do a full conversion. This also funds your certification costs.

**Phase 1 Budget Summary:**

| Item | Cost |
|---|---|
| SAP Certifications (4 resources) | ₹2L–₹2.8L |
| SAP PartnerEdge registration | ₹0 (Free) |
| SAP Learning Hub (1 year, partner edition) | ₹1.22L + GST |
| Pre-sales deck + SOW templates (internal effort) | ₹0 |
| Contingency | ₹50K |
| **Phase 1 Total** | **₹3.7L–₹4.5L** |

---

### Phase 2: Capability Build (Months 4–9) | Budget: ₹4–8L

**Goal:** Get hands-on experience before committing to a live client project.

#### Step 2.1 — Shadow / Sub-contract Engagement

> *This follows McKinsey's "Borrow" capability model: acquire tacit knowledge by embedding in an existing expert's delivery before running solo.*

Find one mid-size SAP partner (not a Big 4 competitor — look at 50–300 person SAP-focused firms) currently executing a Brownfield project and negotiate:
- Waddaya's BASIS/ABAP resources embedded on the project as sub-contractors
- Revenue share or daily rate billing (₹8K–₹15K/day/resource)
- Knowledge transfer: Waddaya team learns end-to-end process while billing

**Decision point:** IF you cannot find a sub-contract opportunity within 60 days → run a full Brownfield conversion on an internal SAP sandbox (available via SAP Learning Hub or SAP CAL on AWS) as a dry-run.

#### Step 2.2 — ABAP Custom Code Remediation Toolkit

This is a **differentiator** that few mid-size SIs build but all conversion projects desperately need.

Build an internal toolkit consisting of:

1. **Custom Code Inventory Template** — structured Excel capturing all Z-objects, usage frequency, and simplification impact
2. **ATC Check Variant** — configured ABAP Test Cockpit variant for `S4HANA_READINESS` checks
3. **SPDD/SPAU Resolution Playbook** — step-by-step for handling dictionary adjustments and modification adjustments post-SUM
4. **Quick-Fix Library** — collection of common ABAP quick-fix patterns (obsolete function modules, BAPI replacements, table splits like BSEG → ACDOCA)
5. **Code Remediation Effort Estimator** — rate card for scoping (e.g., X days per 100 ATC findings of severity HIGH)

> This toolkit becomes **IP** that Waddaya owns and reuses across all future conversion projects — directly compressing delivery cost and improving margin per project.

#### Step 2.3 — FICO Conversion Uplift

FICO is the highest-risk functional gap for conversions. In Brownfield, FICO scope is primarily:
- New Asset Accounting (FI-AA) migration to the new data model
- Profit Centre / Cost Centre restructuring validation
- Universal Journal (ACDOCA) reconciliation

**Options (pick one):**

| Option | Action | Cost | Risk |
|---|---|---|---|
| **A — Train internal** | Assign your strongest FICO resource to a 3-month S/4HANA FICO upskilling course | ₹70K–₹1.2L | Time delay |
| **B — Sub-contract FICO** | Identify a freelance FICO S/4HANA specialist (₹60K–₹1L/month) for first 2 projects | ₹1.2L–₹2L per project | Margin dilution |
| **C — Partner firm** | Formal tie-up with a FICO-strong boutique firm for co-delivery | Revenue share | Dependency risk |

> **Recommendation:** Do Option B for the first project while simultaneously doing Option A for your internal resource. By project #2, bring FICO in-house.

#### Step 2.4 — Waddaya Brownfield Conversion Runbook

Document your own end-to-end Brownfield delivery process using SAP Activate as the base framework. This runbook is your **delivery quality gate** — no project goes live without it.

```mermaid
flowchart LR
    A[Discover\nReadiness Check\nCustom Code Scan\nSystem Sizing] --> B[Prepare\nProject Setup\nSandbox Build\nCertification Check]
    B --> C[Explore\nFit-Gap Analysis\nConfig Delta\nTest Scripts]
    C --> D[Realize\nSUM Execution\nCustom Code Fix\nUnit Testing]
    D --> E[Deploy\nUAT\nCutover Planning\nGo-Live]
    E --> F[Run\nHypercare\nKT to Client\nPost Go-Live Support]
```

Each phase maps to SAP Activate's standard phases: Discover → Prepare → Explore → Realize → Deploy → Run.

**Phase 2 Budget Summary:**

| Item | Cost |
|---|---|
| FICO sub-contract (2 projects × 3 months) | ₹2.4L–₹4L |
| FICO internal training (1 resource) | ₹80K–₹1.2L |
| SAP CAL / AWS sandbox for dry-run | ₹50K–₹80K |
| Toolkit development (internal effort) | ₹0 |
| **Phase 2 Total** | **₹3.7L–₹6L** |

---

### Phase 3: First Revenue (Months 10–18) | Target: ₹60L–₹1.5Cr

**Goal:** Close and deliver your first Brownfield project with an existing ECC client.

#### Client Sequencing Strategy

Do NOT approach all 4 clients at once. Sequence matters:

| Priority | Client Type | Why |
|---|---|---|
| **1st — Pilot client** | Smallest ECC footprint, most trusting relationship, lowest FICO complexity | Safest to learn on; can offer favourable pricing in exchange for reference |
| **2nd — Reference client** | Mid-size, has peer visibility in your target market | Generates word-of-mouth |
| **3rd & 4th** | Full commercial rate, standard SOW | Standard delivery |

#### Pricing Model for Brownfield Conversions

> *Based on SAP Activate's effort model and India market rates for mid-size SI conversions.*

**Effort Driver Categories:**

| Category | Driver | Est. Days |
|---|---|---|
| Technical (BASIS + SUM) | Per ECC system size (Small/Med/Large) | 40–80 days |
| ABAP Custom Code | Per 100 ATC HIGH findings | 15–25 days |
| Functional Testing | Per module in scope | 10–20 days/module |
| Project Management | 15% of total effort | Variable |

**Indicative Rate Card:**

| Client Size | ECC Landscape | Est. Effort | Day Rate | Project Value |
|---|---|---|---|---|
| Small (< ₹100Cr revenue) | 1 system, <500 Z-objects | 120–150 days | ₹15K–₹20K/day | **₹18L–₹30L** |
| Medium (₹100–500Cr) | 2 systems, 500–1500 Z-objects | 200–280 days | ₹15K–₹20K/day | **₹30L–₹56L** |
| Large (₹500Cr+) | 3+ systems, 1500+ Z-objects | 350–500 days | ₹18K–₹25K/day | **₹63L–₹1.25Cr** |

**Revenue Projection (Conservative):**

| Scenario | Projects in Year 1 | Avg Value | Revenue |
|---|---|---|---|
| Conservative | 2 Brownfield projects | ₹30L each | **₹60L** |
| Base | 3 Brownfield projects | ₹35L avg | **₹1.05Cr** |
| Upside | 4 projects (3 Brownfield + 1 Bluefield pilot) | ₹40L avg | **₹1.6Cr** |

> This is **incremental revenue on top of Waddaya's existing revenue base** — not replacing anything.

---

## 6. SAP Partnership Roadmap

```mermaid
timeline
    title SAP Partnership Progression
    2026 Q2 : Register SAP PartnerEdge Ecosystem (Free)
             : Access to SAP Learning Hub
    2026 Q3 : Achieve first 4 certifications
             : Begin SAP Service partner application
    2026 Q4 : SAP PartnerEdge Service Partner (Registered)
             : Access to SAP Partner portal, tools, go-to-market support
    2027 Q1 : First conversion project completed
             : Apply for SAP PartnerEdge Gold (requires 2+ certifications + revenue proof)
    2027 Q2 : Combine with AWS Partnership
             : Position as SAP on AWS migration partner
```

**AWS + SAP Synergy:** Given your AWS partnership interest, there is a specific sweet spot here — many Brownfield conversions also involve a migration from on-prem to **SAP on AWS** (RISE with SAP or self-managed). This is a dual revenue opportunity: Waddaya bills for the conversion AND the AWS infrastructure setup/migration. AWS also has MSSP and SAP co-sell programs that fund partner marketing.

---

## 7. Risk Register

| Risk | Probability | Impact | Mitigation |
|---|---|---|---|
| First Brownfield project goes over budget due to inexperience | High | High | Price conservatively; build 20% buffer into SOW; sub-contract for safety |
| FICO complexity underestimated in client landscape | Medium | High | FICO sub-contractor on speed dial; include FICO risk clause in SOW |
| SAP PartnerEdge approval delayed | Medium | Medium | Begin certifications in parallel; can bill without partner status initially |
| Existing ECC client goes with Big 4 instead | Medium | High | Pre-empt with Readiness Assessment — they'll pay you first, then convert |
| Key BASIS/ABAP resource leaves mid-project | Low | Very High | Cross-train minimum 2 people per role; knowledge captured in runbook |
| S/4HANA version compatibility issues (older ECC version) | Medium | Medium | Run Readiness Check early; scope version upgrade if needed |
| Customer expects Greenfield capabilities from Brownfield partner | Medium | Medium | Set scope clearly in SOW; position Brownfield-first as deliberate strategy |

---

## 8. Investment vs. Return Summary

| Phase | Timeline | Investment | Expected Revenue | Net |
|---|---|---|---|---|
| Phase 1: Foundation | Months 1–3 | ₹4.5L | ₹2L–₹6L (Readiness Assessments) | ₹0–₹1.5L |
| Phase 2: Capability Build | Months 4–9 | ₹6L | ₹2L–₹5L (sub-contracting income) | Break-even |
| Phase 3: First Revenue | Months 10–18 | ₹2L (operating) | ₹60L–₹1.6Cr | **₹50L–₹1.5Cr net** |
| **Total 18 months** | | **₹12.5L–₹14L** | **₹64L–₹1.7Cr** | **₹50L–₹1.56Cr** |

> **Margin note:** Brownfield projects at Waddaya's scale should target **40–55% gross margin** once the toolkit and runbook are built — significantly better than typical new implementation projects which run at 25–35% in the first year.

---

## 9. First 30-Day Action Plan

| Day | Action | Owner | Output |
|---|---|---|---|
| 1–3 | Identify 2 BASIS and 2 ABAP resources for S/4HANA certification track | MD | Named resource list |
| 1–5 | Register on SAP PartnerEdge Ecosystem portal | MD / Admin | Partner account created |
| 5–10 | Enrol BASIS lead in C_TS413 conversion certification course | BASIS Lead | Enrollment confirmed |
| 7–14 | Run SAP Readiness Check on your most trusted/accessible ECC client | BASIS + ABAP Lead | Readiness report |
| 10–15 | Draft S/4HANA Readiness Assessment service offering (1-pager + pricing) | MD | Sales artifact |
| 15–20 | Shortlist 2–3 mid-size SAP partners for shadow/sub-contract approach | MD | Outreach shortlist |
| 20–25 | Present Readiness Assessment findings to Client #1, propose next step | MD | Proposal / LOI |
| 25–30 | Subscribe to SAP Learning Hub (partner edition) | Admin | Team access enabled |

---

## 10. Capability Build Architecture (Long View)

```mermaid
graph TD
    A[Waddaya SAP Conversions Practice] --> B[Technical Pillar]
    A --> C[Functional Pillar]
    A --> D[PM & Quality Pillar]
    A --> E[Pre-Sales Pillar]

    B --> B1[BASIS: SUM Execution\nSystem Sizing\nOS/DB Migration]
    B --> B2[ABAP: Custom Code Remediation\nATC Analysis\nQuick-Fix Library]
    B --> B3[Infrastructure: SAP on AWS\nHANA Sizing\nHA/DR Setup]

    C --> C1[SD: Order-to-Cash Testing\nS4 Simplifications]
    C --> C2[MM: Procure-to-Pay Testing\nMRP Live readiness]
    C --> C3[FICO: New Asset Accounting\nUniversal Journal\nProfitability]

    D --> D1[SAP Activate PM\nProject Charter\nRisk Register]
    D --> D2[Brownfield Runbook\nCutover Checklist\nHypercare SOP]

    E --> E1[Readiness Assessment\nService Offering]
    E --> E2[ROI Calculator\nfor ECC Clients]
    E --> E3[Reference Stories\nCase Studies]
```

---

## Appendix A: Key SAP Tools for Conversion Practice

| Tool | Phase | Who Uses It | Purpose |
|---|---|---|---|
| SAP Readiness Check (`/SDF/RC_START_CHECK`) | Pre-project | BASIS | Full system assessment — custom code, simplifications, sizing |
| SAP Software Update Manager (SUM) | Realize | BASIS | Core conversion tool — upgrades ECC to S/4HANA |
| ABAP Test Cockpit (ATC) | Pre-project + Realize | ABAP | Custom code issue identification |
| ABAP Development Tools (ADT) in Eclipse | Realize | ABAP | Custom code remediation with Quick Fixes |
| SPDD / SPAU / SPAU_ENH | Post-SUM | ABAP | Dictionary and modification adjustment transactions |
| SAP Landscape Transformation (SLT) | Realize (Bluefield) | BASIS + ABAP | Real-time data replication for Bluefield |
| SAP LTMC / LTMOM | Realize | Functional | Legacy data migration (master data) |
| SAP Solution Manager (SolMan) | All phases | BASIS + PM | Project management, test management, ChaRM |

---

## Appendix B: Recommended Training Path

| Resource | Content | Cost | Priority |
|---|---|---|---|
| SAP Learning Hub (Partner Edition) | Full S/4HANA curriculum, 4 exam vouchers/year | ₹1.22L/year + GST | HIGH — buy first |
| SAP openSAP (free) | Free online courses: S/4HANA overview, simplifications | ₹0 | HIGH — start immediately |
| SAP Community Blogs | Brownfield series by SAP (10-part blog series on system conversion) | ₹0 | HIGH |
| Udemy / LinkedIn Learning | Supplementary ABAP S/4HANA content | ₹5K–₹15K | MEDIUM |
| SAP TechEd recordings | Annual conference content, architecture deep-dives | ₹0 (YouTube) | MEDIUM |

---

*This document follows SAP Activate Methodology (SAP's official delivery framework) and McKinsey's Build-Borrow-Buy Capability Model. All financial figures are in INR and based on India market benchmarks for mid-size SAP service partners as of 2026.*

*Next review: 30 days from issue date.*
