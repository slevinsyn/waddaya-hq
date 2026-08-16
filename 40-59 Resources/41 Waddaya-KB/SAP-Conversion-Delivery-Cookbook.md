# SAP Conversion Delivery Cookbook
## Waddaya Solution — Consultant Field Guide

**Version:** 1.0 | **Date:** March 2026 | **Audience:** BASIS Consultants, ABAP Developers, Functional Consultants
**Methodology Base:** SAP Activate (SAP's official delivery framework)
**Applies to:** Brownfield (System Conversion) — primary; Bluefield and Greenfield references included

---

> **How to use this cookbook:**
> Read Chapter 0 before touching a client system. Read Chapter 1 before committing to a project timeline. Use Chapters 2–7 on the job — one chapter per project phase. Every step tells you **who does it**, **what tool to use**, **what the output is**, and **how long it should take**. If a step has a ⚠️ it means things commonly go wrong here — read the note before proceeding.

---

## Chapter 0: Training Infrastructure Setup
### (Do this before your first client project — not during)

You cannot learn S/4HANA conversion on a client system. You need your own sandbox. This chapter tells you exactly how to set one up in 2–4 hours, and what to install on your laptop.

---

### 0.1 What You Need on Your Laptop

Install these tools **before** you do anything else. All are free.

| Tool | What it does | Where to get it | Install time |
|---|---|---|---|
| **SAP GUI 7.7 or higher** | Primary SAP client for all BASIS/ABAP work | SAP Software Downloads (requires S-user) | 30 min |
| **Eclipse IDE (2024-06 or later)** | Required for ABAP Development Tools (ADT) | https://www.eclipse.org/downloads/ | 20 min |
| **ABAP Development Tools (ADT) plugin** | S/4HANA code remediation, Quick Fixes — cannot use SE80 for this | Install from Eclipse → Help → Eclipse Marketplace → search "ABAP" | 15 min |
| **SAP Business Client 7.0** | S/4HANA Fiori launchpad access from desktop | SAP Software Downloads | 20 min |
| **WinSCP or FileZilla** | File transfer to SAP server (SUM logs, transport files) | https://winscp.net | 5 min |
| **PuTTY or MobaXterm** | SSH access to SAP Linux server for SUM execution | https://putty.org | 5 min |
| **7-Zip** | Extract SAP archives (.SAR, .ZIP) | https://www.7-zip.org | 5 min |
| **SAP Download Manager** | Batch download of SAP patches and SUM from SAP Portal | SAP Support Portal | 10 min |

**S-User Account (mandatory):** Every consultant needs their own SAP S-User ID to access SAP Support Portal, download SUM, and raise OSS messages. If you don't have one, ask your MD to request one via SAP PartnerEdge portal. **Do not share S-Users — it violates SAP licensing.**

---

### 0.2 Set Up Your Practice S/4HANA System via SAP Cloud Appliance Library (CAL)

SAP CAL gives you a fully working S/4HANA system on AWS in about 2 hours. This is your primary learning environment. **Use this for training — never use client systems for practice.**

**Cost:** ~$3–5 USD/hour of runtime on AWS (stop the instance when not in use — monthly cost if used 4 hrs/day ≈ ₹6,000–9,000). This is the right system for: learning SUM, running ATC, practising Readiness Check, testing SPDD/SPAU resolution.

#### Step-by-Step: SAP CAL Setup

**Prerequisites:** AWS account (free to create), SAP S-User ID

| Step | Action | Who | Time |
|---|---|---|---|
| 1 | Go to [https://cal.sap.com](https://cal.sap.com) → click **Log On** → use your SAP S-User to log in | BASIS | 5 min |
| 2 | Click **Appliances** → search for **"SAP S/4HANA Fully-Activated Appliance"** → select the latest version (e.g., 2023 or 2022) | BASIS | 5 min |
| 3 | Click **Create Instance** → select **Amazon Web Services (AWS)** as the cloud provider | BASIS | 2 min |
| 4 | Click **Connect Cloud Provider Account** → paste in your AWS Access Key ID and Secret Access Key (from AWS IAM → create a user with `AdministratorAccess` for now) | BASIS | 10 min |
| 5 | Choose a region — **ap-south-1 (Mumbai)** for lowest latency from India | BASIS | 1 min |
| 6 | Select instance type — **r5.4xlarge** (minimum for S/4HANA; 128GB RAM required) — expected cost ~$3–4/hr | BASIS | 1 min |
| 7 | Set a **master password** (store it — you will need it for all system users: DDIC, SAP*, BASISADM) | BASIS | 2 min |
| 8 | Set **scheduled suspension**: configure it to auto-stop after 8 hours to avoid runaway costs | BASIS | 2 min |
| 9 | Click **Create** → wait 60–90 minutes for deployment | BASIS | 90 min |
| 10 | Once deployed, download the **instance details** — it gives you IP address, SID, instance number, and all passwords | BASIS | 5 min |
| 11 | Add the instance IP to SAP GUI as a new connection: System ID = **S4H**, Instance = **00**, Host = the IP address | BASIS | 5 min |
| 12 | Log in to SAP GUI using client **100**, user **BASISADM**, password from instance details | BASIS | 2 min |

**Done when:** You can log into SAP GUI and see the S/4HANA system running (run transaction **SMICM** to confirm ICM is active).

> ⚠️ **Cost control:** Always **Suspend** (not Terminate) the instance when not in use. Terminating deletes everything. Suspending stops billing for compute but retains storage (~$5–15/month for storage even when suspended). Set a billing alert in AWS at $100/month.

---

### 0.3 Set Up a Practice ECC Source System (for SUM Practice)

To practice the full Brownfield conversion, you need an ECC source system to convert. Two options:

**Option A — SAP CAL ECC system (recommended):**
On SAP CAL, search for **"SAP ERP Fully Activated"** or **"SAP NetWeaver"** appliance. Deploy the same way as above. This is your "ECC before conversion" environment. You will practice running SUM to convert it to S/4HANA.

**Option B — Use client's sandbox or development system (only with written client permission):**
Some clients have a non-production ECC system they are willing to lend for this. Always get written approval. Never run SUM on production without a full cutover plan.

---

### 0.4 Daily Learning Path (Before First Project)

Work through this sequence. Budget 4–6 weeks if you spend 2 hours/day.

| Week | What to study | Where | Role |
|---|---|---|---|
| Week 1 | SAP openSAP: "SAP S/4HANA — An Introduction" (free, ~5 hours) | https://open.sap.com | All roles |
| Week 1 | Read SAP Simplification List for target S/4HANA version — understand what changed from ECC | SAP Help Portal → search "Simplification List" | ABAP, Functional |
| Week 2 | Run SAP Readiness Check on your CAL ECC system — read and understand the output | Your ECC CAL instance | BASIS, ABAP |
| Week 2 | Run ATC with S4HANA_READINESS check variant on your CAL ECC system | Your ECC CAL instance | ABAP |
| Week 3 | SAP openSAP: "Software Update Manager for System Conversion" (free) | https://open.sap.com | BASIS |
| Week 3 | Execute SUM on your ECC CAL system — full conversion to S/4HANA (no need to succeed — the process is the lesson) | ECC + S/4HANA CAL instances | BASIS |
| Week 4 | Practise SPDD and SPAU resolution on the converted system | Your converted S/4HANA CAL | ABAP |
| Week 4 | SAP openSAP: "Implementing SAP S/4HANA Finance" | https://open.sap.com | Functional (FICO focus) |
| Week 5–6 | Work through the SAP Learning Hub conversion curriculum (if subscribed) | SAP Learning Hub | All roles |
| Ongoing | Read SAP Community blogs — search "brownfield conversion" | https://community.sap.com | All roles |

---

## Chapter 1: Know Your Timeline Before You Commit
### (Read this before any client scoping call)

The single most dangerous thing a consultant can do is give a client a timeline without understanding these numbers. Brownfield conversions take 6–16 months depending on system complexity. Here is how to calibrate.

---

### 1.1 Project Size Classification

Before any project starts, classify the client's system using this table. Run the SAP Readiness Check to get most of these numbers.

| Factor | Small | Medium | Large |
|---|---|---|---|
| **ECC Landscape** | 1 system | 1–2 systems | 2+ systems |
| **Number of Z/Y objects (custom code)** | < 500 | 500–1,500 | 1,500+ |
| **Active modules in scope** | 2–3 (e.g., SD, MM) | 4–5 | 6+ (incl. FICO, PP, PM) |
| **Database size** | < 500 GB | 500 GB – 2 TB | > 2 TB |
| **Number of active users** | < 100 | 100–500 | 500+ |
| **Number of interfaces (IDOCs, RFCs, APIs)** | < 20 | 20–60 | 60+ |
| **Client's IT team involvement** | Low (Waddaya-led) | Medium | High (joint team) |

---

### 1.2 Realistic Timeline by Phase and Project Size

This is your commitment table. Do not promise anything outside these ranges without escalating to the MD.

```
Phase              | Small       | Medium      | Large
-------------------|-------------|-------------|-------------
Discover           | 2–3 weeks   | 3–4 weeks   | 4–6 weeks
Prepare            | 3–4 weeks   | 4–6 weeks   | 6–8 weeks
Explore            | 4–6 weeks   | 6–8 weeks   | 8–12 weeks
Realize            | 12–16 weeks | 16–24 weeks | 24–36 weeks
Deploy             | 3–5 weeks   | 5–7 weeks   | 7–10 weeks
Run (Hypercare)    | 3–4 weeks   | 4–6 weeks   | 6–8 weeks
-------------------|-------------|-------------|-------------
TOTAL              | 27–38 wks   | 38–55 wks   | 55–80 wks
                   | (7–9 months)| (10–13 mth) | (14–20 mths)
```

> **Tell your client this up front, in writing.** Clients who find out the timeline mid-project cause the most damage — scope disputes, resource conflicts, delayed go-lives, and payment disputes.

---

### 1.3 What Makes Projects Take Longer (The Real Killers)

| Risk factor | Impact | What to do |
|---|---|---|
| Client has not cleaned up unused custom code | +4–8 weeks in Realize | Run Readiness Check first; propose a clean-up sprint before conversion |
| FICO New Asset Accounting migration (mandatory in S/4) | +3–6 weeks | Engage FICO specialist early; do not underestimate this |
| Client insists on interface testing for all 60+ interfaces | +4–6 weeks | Agree on interface test scope in Explore phase — not all interfaces need regression |
| SAP HANA migration required (ECC not on HANA yet) | +2–4 weeks | Flag in Discover — DMO (Database Migration Option) via SUM adds time and risk |
| Client decision delays (e.g., "we'll decide on the cutover date next month") | +4–12 weeks | Define decision gates in the project charter; MD must escalate |
| First SUM trial run fails | +2–3 weeks | Always budget 2–3 SUM trial runs before production cutover run |

---

## Chapter 2: Discover Phase
### Telling the Client What They're Getting Into
**Timeline: 2–6 weeks | Who: BASIS (lead) + ABAP**

The Discover phase is your pre-project assessment. Its job is to give you (and the client) a realistic picture of the effort, risk, and cost before you sign a Statement of Work. Never skip this.

---

### 2.1 Run the SAP Readiness Check

This is a free SAP tool already present in any ECC system version EHP5 and above. It runs automated checks and produces a report covering custom code, simplifications, infrastructure, and licensing impacts.

**Prerequisites:** You need RFC access to the client's ECC system (DEV or QAS — never PRD for this).

| Step | Actor | Action | Tool | Output |
|---|---|---|---|---|
| 1 | BASIS | Log in to client ECC system → run transaction `/SDF/RC_START_CHECK` | SAP GUI | Readiness Check wizard opens |
| 2 | BASIS | Select scope: tick all modules active in the system (SD, MM, FICO etc.) | GUI | Scope defined |
| 3 | BASIS | Click **Start** → let the check run (takes 1–4 hours depending on system size) | Background job | System check completes |
| 4 | BASIS | Go to `/SDF/RCF` to review results or download the HTML/PDF report | SAP GUI | Readiness Check report |
| 5 | ABAP | Review the **Custom Code** section — note count of findings by priority (High / Medium / Low) | Report | Custom code risk score |
| 6 | BASIS | Review the **Simplification Items** section — note mandatory items flagged as "action required" | Report | Simplification action list |
| 7 | BASIS | Review **Infrastructure** section — check if HANA is already in use; if not, flag DMO requirement | Report | Infrastructure assessment |
| 8 | MD/PM | Wrap all findings into the **S/4HANA Readiness Assessment** client-facing document | Word/PPT | Billable client deliverable |

> ⚠️ **Common mistake:** Consultants run the check and email the raw report to the client. Do not do this. The raw report has 100+ pages of technical content. Always translate it into a 4–6 page summary with effort estimates and risk colour coding (Red/Amber/Green) before presenting.

**Done when:** Client has received and acknowledged the Readiness Assessment report.

---

### 2.2 Custom Code Volume Analysis

The Readiness Check gives you a count of Z/Y objects. Now you need to understand the remediation effort.

| Step | Actor | Action | Tool | Output |
|---|---|---|---|---|
| 1 | ABAP | Run transaction `ATC` in ECC → Settings → Check Variant → select or create `S4HANA_READINESS` | SAP GUI | ATC check variant ready |
| 2 | ABAP | Schedule an ATC run: select Object Set = All Z/Y objects (or use program `RS_ABAP_XPRA_TOOL`) | ATC | ATC run scheduled |
| 3 | ABAP | Wait for ATC run to complete (30 min to several hours) → review results in ATC result list | ATC | List of findings by priority |
| 4 | ABAP | Export ATC findings to Excel → categorise by: Priority / Program name / Root cause type | Excel | Custom Code Inventory sheet |
| 5 | ABAP | For each HIGH priority finding, estimate remediation effort (use: 2–4 hrs per HIGH finding as baseline) | Excel | Effort estimate by object |
| 6 | ABAP | Sum up total remediation effort → add 30% buffer for regression testing | Excel | Total ABAP remediation effort |

**Key ATC finding categories to look for:**

| Finding Type | What it means | Typical fix |
|---|---|---|
| Obsolete function modules | ECC FMs replaced by S/4 equivalents | Replace with S/4 equivalent; check SAP Note for mapping |
| Table access on split tables (e.g., BSEG) | BSEG split into multiple tables in S/4 | Rewrite SELECT to use new CDS views or ACDOCA |
| SELECT with mandt-independent access | S/4 mandates client handling | Add `MANDT` to WHERE clause |
| Direct table updates (no LUW) | Not supported in S/4 HANA | Refactor to use BAPIs or RAP |
| Obsolete transactions | S/4 removed or renamed transactions in FIORI | Update menu entries; confirm Fiori app replacement |

---

### 2.3 System Sizing Check

BASIS must confirm that the target infrastructure can support S/4HANA.

| Check | Tool | Where to find it |
|---|---|---|
| Current DB size | `DB02` transaction in ECC | Check current size and project growth |
| HANA DB sizing | SAP Quick Sizer (https://quick-sizer.sap.com) | Input current DB size and user count → get HANA server spec |
| CPU / Memory for HANA | SAP HANA hardware directory | https://www.sap.com/dmc/exp/2014-09-02-hana-hardware/enEN/#/solutions=Servers |
| Current ECC OS | `SM51` → server info | Must be Linux for S/4HANA on-prem (Windows not supported for application server) |

> ⚠️ **If the client's ECC is on Windows:** S/4HANA application layer requires Linux. This adds a platform migration on top of the conversion. Flag this immediately — it extends the Realize phase by 4–8 weeks and may need a hardware budget conversation with the client.

**Done when (Discover Phase Exit Criteria):**
- [ ] Readiness Check report delivered to client
- [ ] Custom code inventory with effort estimate completed
- [ ] Infrastructure sizing assessment done
- [ ] Project timeline and investment estimate agreed with client
- [ ] Go / No-Go decision signed off by client MD and Waddaya MD

---

## Chapter 3: Prepare Phase
### Setting Up the Project Engine
**Timeline: 3–8 weeks | Who: BASIS (lead) + PM**

The Prepare phase is about project infrastructure — not SAP configuration. You're setting up the systems, roles, tools, and governance structure that will carry the project to go-live.

---

### 3.1 Project Charter and Governance Setup

Before any technical work starts, establish governance.

| Document | What it contains | Owner |
|---|---|---|
| **Project Charter** | Scope, objectives, timeline, budget, assumptions, exclusions | MD / PM |
| **RACI Matrix** | Who is Responsible / Accountable / Consulted / Informed for each deliverable | PM |
| **Risk Register** | All known risks with probability, impact, and mitigation | PM |
| **Communication Plan** | Steering committee cadence, weekly status report format, escalation path | PM |
| **System Landscape Document** | Current ECC landscape, target S/4HANA landscape, transport routes | BASIS |
| **Cutover Strategy (draft)** | High-level cutover approach — refined in Deploy phase | BASIS + PM |

> The Project Charter must be signed by the client's decision-maker before Waddaya raises an invoice for any work beyond the Discover phase.

---

### 3.2 Landscape Setup — Conversion Systems

You need a conversion path through the system landscape. A standard 3-system landscape for Brownfield:

```
[ECC DEV] ──transport──► [ECC QAS] ──transport──► [ECC PRD]
     │                        │                        │
     ▼ (SUM conversion)       ▼ (SUM conversion)       ▼ (SUM conversion — Go-Live)
[S4 DEV] ──transport──► [S4 QAS] ──transport──► [S4 PRD]
```

Each system is converted **independently** using SUM. The DEV conversion happens first, QAS second (used for UAT), and PRD last (Go-Live). Transports flow as normal between the converted systems.

| Step | Actor | Action | Output |
|---|---|---|---|
| 1 | BASIS | Create system copy of ECC DEV → this becomes the S4 DEV (conversion happens on the copy, not original) | S4 DEV copy ready |
| 2 | BASIS | Confirm all transport routes in STMS — freeze transports in DEV during active SUM conversion window | Transport freeze confirmed |
| 3 | BASIS | Install SAP Host Agent (latest version) on all target servers — required for SUM | Host Agent installed |
| 4 | BASIS | Apply latest SPAM/SAINT update on source ECC systems | SPAM/SAINT patched |
| 5 | BASIS | Apply SAP Notes flagged as mandatory in Readiness Check (use SNOTE) | Mandatory notes applied |
| 6 | BASIS | Pre-check disk space: SUM needs at least 50% free space in `/usr/sap` and DB log volumes | Space confirmed |
| 7 | BASIS | Download SUM from SAP Support Portal (search "Software Update Manager") — latest version | SUM archive downloaded |
| 8 | BASIS | Extract SUM to `/usr/sap/SUM` directory on the ECC DEV server | SUM directory ready |

---

### 3.3 Download the SAP S/4HANA Target Software Stack

| Step | Actor | Action | Tool |
|---|---|---|---|
| 1 | BASIS | Go to SAP Maintenance Planner (https://apps.support.sap.com/sap/support/mp) | Browser |
| 2 | BASIS | Create a new plan → select "Convert my SAP ERP to SAP S/4HANA" | Maintenance Planner |
| 3 | BASIS | Input your current ECC release, SP level, and installed components | Maintenance Planner |
| 4 | BASIS | Maintenance Planner generates the exact list of software packages to download (the "stack.xml") | Stack file generated |
| 5 | BASIS | Download all packages listed using SAP Download Manager (this can be 50–200 GB) | SAP Download Manager |
| 6 | BASIS | Place downloaded files in the SUM working directory as instructed | Files in place |

> ⚠️ **The stack.xml is your blueprint.** Never manually select software packages — always use Maintenance Planner to generate the stack. Using the wrong package combination causes SUM to fail mid-run.

**Done when (Prepare Phase Exit Criteria):**
- [ ] Project Charter signed
- [ ] System landscape documented and copy of ECC DEV available
- [ ] SUM installed on DEV server
- [ ] Software stack downloaded and placed in SUM directory
- [ ] All mandatory pre-notes applied (via SNOTE)

---

## Chapter 4: Explore Phase
### Analysis, Test Planning, and Code Remediation Kickoff
**Timeline: 4–12 weeks | Who: ABAP (lead) + Functional + BASIS**

The Explore phase is where you plan exactly what needs to change — in custom code, configuration, and test scripts. The biggest deliverable is the **Custom Code Remediation Plan** and the **Test Script Library**.

---

### 4.1 Custom Code Remediation Planning

You already have the ATC findings from Discover. Now you convert that list into a work plan.

| Step | Actor | Action | Output |
|---|---|---|---|
| 1 | ABAP Lead | Open ATC findings export → group findings by root cause type (see categories in Chapter 2.2) | Grouped findings list |
| 2 | ABAP Lead | Assign each group to a specific ABAP developer based on their familiarity with the Z-objects | Work assignments |
| 3 | ABAP Developer | For each HIGH priority object: open code in SE80 or ADT → understand the current logic → plan the fix (do not fix yet — plan first) | Fix approach per object |
| 4 | ABAP Lead | Review fix approaches — challenge complexity estimates — call out any object that may need redesign (not just fix) | Reviewed plan |
| 5 | ABAP Lead | Build a sprint-style remediation schedule: batch objects by module → fix SD-related objects together, MM-related together | Remediation sprint plan |
| 6 | ABAP Lead | Set up a transport request specifically for custom code remediation changes (separate from config transports) | TR created |

**Key principle:** Fix custom code in DEV, test in QAS — do NOT fix on QAS directly. All fixes travel via transport.

---

### 4.2 Functional Test Script Preparation

Functional consultants build test scripts now — before SUM runs — so that testing can start immediately after conversion.

| Step | Actor | Action | Output |
|---|---|---|---|
| 1 | Functional (SD) | List all critical SD business processes: Order-to-Cash end-to-end, pricing, output, delivery, billing | Process list |
| 2 | Functional (MM) | List all critical MM processes: Purchase Order, GR/IR, Invoice Verification, MRP run | Process list |
| 3 | Functional (FICO) | List FICO processes: GL posting, Asset Accounting (critical in S/4), cost centre allocation, AR/AP | Process list |
| 4 | Each functional | Write test scripts: for each process — step-by-step transaction sequence, input data, expected output | Test scripts in Excel |
| 5 | Functional Lead | Review all test scripts — verify they cover critical integration points (e.g., SD billing → FI document) | Reviewed test library |
| 6 | PM | Load test scripts into test management tool (SAP Solution Manager, or a simple shared Excel tracker) | Test library ready |

> 💡 **Tip:** The test scripts you write here will be reused for EVERY wave of testing (unit test, integration test, UAT). Invest the time to make them thorough — they save weeks later.

---

### 4.3 Simplification Item Review

The Readiness Check flagged mandatory simplification items. Functional consultants must review each one.

| Step | Actor | Action |
|---|---|---|
| 1 | Functional | Open Simplification List (download from SAP Help Portal → search "Simplification List S/4HANA 2023") |
| 2 | Functional | Cross-reference each item flagged in your client's Readiness Check against the Simplification List |
| 3 | Functional | For each mandatory item: document the business impact, required config change, and who will verify |
| 4 | ABAP | For each item with custom code impact: add to ATC remediation backlog |
| 5 | Functional | Present simplification items to client business owner — get sign-off that they understand the impacts |

**Common mandatory simplifications in SD/MM/FICO:**

| Area | What changed in S/4HANA | Action needed |
|---|---|---|
| SD — Availability Check | New logic in aATP (optional but recommended) | Decision required from client: use aATP or retain classical ATP? |
| MM — Material Ledger | Activated by default in S/4HANA | If client uses actual costing, validate configuration; ensure migration object is run |
| FICO — Asset Accounting | New Asset Accounting (FI-AA) is mandatory | Migration of asset data to new FI-AA model is required — this is NOT optional |
| FICO — Universal Journal | BSEG and other tables consolidated into ACDOCA | All custom reports reading BSEG must be remediated to use ACDOCA or CDS views |
| PM/CS | Functional location changes | Review plant maintenance structure if client uses PM |

**Done when (Explore Phase Exit Criteria):**
- [ ] Custom code remediation plan finalised and sprint-scheduled
- [ ] Functional test scripts complete for all in-scope modules
- [ ] Simplification items reviewed and impacts documented
- [ ] Client business owners have signed off on simplification impacts
- [ ] FICO New Asset Accounting migration approach confirmed

---

## Chapter 5: Realize Phase
### The Actual Conversion Work
**Timeline: 12–36 weeks | Who: All roles — this is the biggest phase**

The Realize phase is where 70% of the total project effort happens. It runs in parallel streams: ABAP is remediating code, BASIS is running SUM trial conversions, and Functional is testing. These streams must be coordinated carefully.

```mermaid
gantt
    title Realize Phase — Parallel Work Streams
    dateFormat  YYYY-MM-DD
    section ABAP Stream
    Custom Code Remediation (High priority)   :a1, 2026-01-01, 6w
    Custom Code Remediation (Medium priority) :a2, after a1, 4w
    Regression test ABAP objects              :a3, after a2, 3w
    section BASIS Stream
    SUM Trial Run 1 (DEV)                     :b1, 2026-01-01, 2w
    Fix SUM issues from Trial 1               :b2, after b1, 1w
    SUM Trial Run 2 (DEV)                     :b3, after b2, 2w
    SUM Production Run (DEV)                  :b4, after a1, 2w
    SUM Trial Run 1 (QAS)                     :b5, after b4, 3w
    section Functional Stream
    Unit Testing (post DEV conversion)        :f1, after b4, 3w
    Integration Testing Wave 1                :f2, after f1, 3w
    Integration Testing Wave 2                :f3, after f2, 3w
    UAT                                       :f4, after b5, 4w
```

---

### 5.1 Custom Code Remediation (ABAP)

Work through the remediation sprint plan built in Explore. For each Z-object assigned:

| Step | Actor | Action | Tool |
|---|---|---|---|
| 1 | ABAP Developer | Open object in **ADT (Eclipse)** — not SE80 (SE80 does not support Quick Fixes for S/4) | ADT |
| 2 | ABAP Developer | Run ATC check on the specific object: Right-click → Run as → ABAP Test Cockpit | ADT |
| 3 | ABAP Developer | Review ATC findings for this object → for each finding, click the **Quick Fix** option if available | ADT |
| 4 | ABAP Developer | For findings with no Quick Fix: manually update the code based on the linked SAP Note | SE80 / ADT |
| 5 | ABAP Developer | After fixing: run unit test / test the specific transaction to confirm the fix works | SAP GUI |
| 6 | ABAP Developer | Release the fix in a transport request | SE01 |
| 7 | ABAP Lead | Import transport to QAS → run ATC again on QAS to confirm finding is resolved | ATC on QAS |
| 8 | ABAP Lead | Update Custom Code Inventory tracker: mark object as "Remediated" with fix date | Excel tracker |

**Most common ABAP fixes and how to do them:**

**Fix 1 — Obsolete Function Module replacement:**
```
Old code: CALL FUNCTION 'OLD_FM_NAME' ...
Check the SAP Note linked in ATC finding for the replacement FM.
New code: CALL FUNCTION 'NEW_FM_NAME' ... (with updated parameter mapping)
```

**Fix 2 — BSEG access (most common in FICO-adjacent Z-programs):**
```
Old code: SELECT * FROM BSEG WHERE ...
New approach (option A — use ACDOCA for Universal Journal items):
  SELECT * FROM ACDOCA WHERE RBUKRS = ... AND GJAHR = ... AND BELNR = ...
New approach (option B — use CDS view BKPF_ACDOCA):
  SELECT ... FROM BKPF_ACDOCA WHERE ...
Note: Ensure the fields you need are available in ACDOCA — some fields do not exist there.
```

**Fix 3 — Client-independent table access:**
```
Old code: SELECT * FROM T001 .   "No WHERE with MANDT
New code: SELECT * FROM T001 WHERE MANDT = SY-MANDT.
```

> ⚠️ **Do not rush remediation to hit a date.** Every unfixed HIGH priority ATC finding is a potential SUM failure or runtime error post go-live. If the timeline is at risk, go back to the MD — do not start cutting corners on code quality.

---

### 5.2 SUM Execution (BASIS) — Step by Step

SUM (Software Update Manager) is the tool that performs the actual technical conversion of the system. You will run it multiple times — trial runs on DEV first, then the real run.

**Pre-SUM checklist (run this before every SUM execution):**

- [ ] System backup completed and verified (FULL backup of DB and file system)
- [ ] All users logged off (check SM04 — only basis admin sessions allowed)
- [ ] Transport buffer cleared — no pending imports in STMS
- [ ] All background jobs completed or cancelled (SM37)
- [ ] Database consistency check passed (DBACOCKPIT or DB-specific tools)
- [ ] Enough free disk space: `/usr/sap/SUM` needs 50 GB free minimum, DB log needs 20% free
- [ ] SPAM/SAINT updated to latest version (transaction SPAM)
- [ ] SAP Host Agent running on the server (check with `saphostctrl -function ListInstances`)

#### SUM Execution Steps:

| Step | Action | Tool | Notes |
|---|---|---|---|
| 1 | SSH into SAP server → switch to `<sid>adm` user | PuTTY/MobaXterm | Never run SUM as root |
| 2 | Navigate to SUM directory: `cd /usr/sap/SUM/exe` | Linux terminal | |
| 3 | Start SUM: `./STARTUP` | Linux terminal | SUM starts a web server on port 4237 |
| 4 | Open browser → go to `http://hostname:4237/lmsl/sumabap/<SID>/index.html` | Chrome/Firefox | SUM UI opens |
| 5 | Log in with your SAP system credentials (DDIC recommended) | SUM web UI | |
| 6 | SUM Step 1 — **Configuration:** Select "System Conversion" → confirm source ECC release → confirm target S/4HANA release | SUM UI | Verify target matches your stack.xml |
| 7 | SUM Step 2 — **Read System:** SUM scans your system → displays what it found (components, SPs, open items) | SUM UI | Review findings — address any "blocking" items before proceeding |
| 8 | SUM Step 3 — **Check Prerequisites:** SUM verifies all pre-conditions are met | SUM UI | Fix any red items; SUM cannot proceed past this with errors |
| 9 | SUM Step 4 — **Preprocessing (pre-downtime):** SUM prepares the system while it is still online — this phase has ZERO downtime and can run for hours/days | SUM UI | Do NOT abort during preprocessing — let it run |
| 10 | SUM Step 5 — **Downtime:** System is taken offline. SUM performs the core conversion. THIS IS YOUR CUTOVER WINDOW. | SUM UI | Duration: 4–24 hours depending on DB size. Monitor actively. |
| 11 | SUM Step 6 — **Postprocessing:** System is back online (on S/4HANA now). SUM completes remaining tasks. | SUM UI | Includes SPDD/SPAU prompts — do not skip these |
| 12 | SUM Step 7 — **SPDD adjustment:** Dictionary object modifications — review each one and decide: accept SAP version or keep modification | SAP GUI (SPDD) | BASIS + ABAP together |
| 13 | SUM Step 8 — **SPAU adjustment:** Repository object modifications (ABAP code, screens, etc.) — same decision for each | SAP GUI (SPAU) | Primarily ABAP |
| 14 | SUM Step 9 — **SUM closes:** Conversion complete. System is now S/4HANA. | SUM UI | Run immediate post-checks |

**Immediate post-SUM checks (do these within 30 minutes of SUM completing):**

| Check | Transaction | What to verify |
|---|---|---|
| System running | SM51 | All app servers are visible and green |
| ICM running | SMICM | HTTP/HTTPS services are active |
| Background jobs | SM37 | System background jobs are running (not stuck) |
| Spool running | SP01 | Spool system is active |
| HANA DB check | DBACOCKPIT | No database errors |
| User login | SU01 | Log in as a business user — verify access works |
| Run a simple transaction | MM03 | Verify a material master can be opened |

> ⚠️ **SUM Trial Runs on DEV:** Plan 2–3 trial runs before the final DEV production run. The first trial run almost always fails or reveals issues. That is expected and fine — the trial run is your rehearsal. Document every error and resolution. By trial run 3, you should achieve a clean run. Only then do you proceed to QAS, and eventually PRD.

---

### 5.3 SPDD and SPAU Resolution

These transactions appear at the end of every SUM run and must be completed before the system is released.

**SPDD — SAP Data Dictionary Modifications:**

| Step | Actor | Action |
|---|---|---|
| 1 | ABAP | Run transaction `SPDD` after SUM completes |
| 2 | ABAP | For each listed object: review the modification (the client's original change vs. SAP's new version) |
| 3 | ABAP | Decision: IF the modification is still valid and needed → re-apply it manually. IF it is no longer needed or SAP's version is better → accept SAP version (Reset to Original) |
| 4 | ABAP | After all SPDD objects are processed → release SPDD in SUM UI to proceed |

**SPAU — Repository Object Modifications:**

| Step | Actor | Action |
|---|---|---|
| 1 | ABAP | Run transaction `SPAU` after SPDD is complete |
| 2 | ABAP | Same decision logic as SPDD but for ABAP programs, function groups, screens, menus |
| 3 | ABAP | For complex modifications: use ADT Quick Diff view to compare original vs. modified code side by side |
| 4 | ABAP | After all SPAU objects processed → release in SUM UI |
| 5 | ABAP | Also run `SPAU_ENH` for enhancement modifications |

> ⚠️ **Rule of thumb:** If a modification was done for a business reason that still exists → keep it (re-apply). If it was a workaround for an old SAP bug → check if SAP fixed it in S/4 and accept SAP version. When in doubt: keep the modification for the first go-live, clean up in a follow-up note to QAS.

---

### 5.4 Functional Testing (post-DEV conversion)

Once the DEV system is converted and ABAP code remediation is deployed, functional consultants begin testing.

**Testing waves in Realize:**

| Wave | What | Who | When | Pass criteria |
|---|---|---|---|---|
| **Wave 1 — Unit Test** | Each functional area tests its own processes in isolation | SD, MM, FICO consultants | After DEV conversion | All critical path transactions open without dumps; core transactions complete end-to-end |
| **Wave 2 — Integration Test** | Cross-functional processes tested end-to-end | All functional + ABAP | After Wave 1 defects fixed | Order-to-Cash, Procure-to-Pay, Record-to-Report cycles complete without error |
| **Wave 3 — Regression Test** | Volume testing + interfaces | Functional + client | After QAS conversion | All interfaces send/receive data correctly; batch jobs complete without error |

**How to log defects:**

Every defect found in testing must be logged with:
- Transaction where the error occurred
- Error message (exact text and message number)
- Screenshot or dump (ST22 dump analysis)
- Severity: Critical (blocks go-live) / Major (workaround exists) / Minor (cosmetic)
- Assigned to: ABAP or Functional or BASIS

> **Critical defects must be fixed before UAT begins.** Do not let defects pile up and hope to fix them in production — they will compound.

---

## Chapter 6: Deploy Phase
### Go-Live Preparation and Cutover
**Timeline: 3–10 weeks | Who: All roles**

The Deploy phase is about precision execution. A failed cutover is the most expensive mistake in a conversion project — business stops, client loses revenue, Waddaya loses the relationship. Plan it like a military operation.

---

### 6.1 UAT (User Acceptance Testing)

UAT runs on the converted QAS system. Client business users (not just IT) must execute this.

| Step | Actor | Action |
|---|---|---|
| 1 | PM | Schedule UAT: 3–5 weeks; assign business users to test scripts | Schedule |
| 2 | Functional | Conduct UAT briefing: walk business users through changed transactions and new Fiori apps | Training session |
| 3 | Business users | Execute test scripts using real business data (not just sample data) | Test execution |
| 4 | Functional | Log all issues raised by business users → triage with ABAP and BASIS | Defect log |
| 5 | ABAP/Functional | Resolve critical UAT defects → deploy fix to QAS → business re-tests | Fix and retest |
| 6 | PM | Get **UAT sign-off** from client business owner — formal written sign-off is mandatory | Sign-off document |

> ⚠️ **Do not agree to go-live without UAT sign-off.** If a client wants to go live without completing UAT, escalate to MD immediately. Going live with untested critical processes is the single biggest risk to client satisfaction and Waddaya's reputation.

---

### 6.2 Cutover Planning

Cutover is the sequence of steps that takes the client from running on ECC PRD to running on S/4HANA PRD. It happens during a planned downtime window (typically a weekend).

**Cutover Strategy document must include:**

| Section | What to define |
|---|---|
| **Go-live date** | Fixed date; agreed with client and announced to business users |
| **Cutover window** | Start and end time (e.g., Friday 8 PM to Monday 6 AM) |
| **Pre-cutover tasks** | Steps before downtime starts (last transports, job freeze, data freeze) |
| **Cutover task list** | Minute-by-minute sequence during downtime (who does what, by when) |
| **Go/No-Go criteria** | Exactly what must be true before you flip the system to live |
| **Rollback plan** | How to restore ECC PRD if something goes catastrophically wrong — and who decides |
| **Hypercare plan** | First 2–4 weeks post go-live support plan |

---

### 6.3 Mock Cutover

**Run at least ONE full mock cutover before the real one.** Do this on a copy of PRD.

| Step | Actor | Action | Duration |
|---|---|---|---|
| 1 | BASIS | Create a PRD copy (system copy) for mock cutover | 1–2 days |
| 2 | All | Execute the cutover task list exactly as written — start the clock | The full cutover window |
| 3 | PM | Note every step that takes longer than planned → adjust task list | During run |
| 4 | All | Record actual duration for SUM on a PRD-size system (this is your go-live downtime estimate) | During run |
| 5 | PM | Debrief: what failed? What was missing? Update the cutover task list | Post-run |

> ⚠️ **The mock cutover is how you know your downtime window is achievable.** If the mock takes 28 hours and your client agreed to a 20-hour window — you have a problem to solve NOW, not on go-live weekend.

---

### 6.4 Production Cutover Execution

| Day | Tasks |
|---|---|
| **T-5 (5 days before go-live)** | Final transport imports to PRD, freeze all new development, communicate blackout to users |
| **T-2** | Close all open SD/MM/FI documents that cannot be migrated (open sales orders, POs — check simplification list) |
| **T-0 (Go-live day — start of downtime)** | Lock users (`SU10` → mass lock), stop all batch jobs, trigger final data export if any |
| **T-0 + 1hr** | Start SUM on PRD — this is the real run |
| **During SUM** | BASIS monitors every phase; PM keeps client informed; ABAP on standby for SPDD/SPAU |
| **SUM complete** | Run post-SUM checks (see Chapter 5.2 checklist), SPDD/SPAU resolution |
| **Functional sign-off** | Each functional lead runs 3–5 critical smoke tests on PRD — confirms system is operational |
| **Go/No-Go call** | PM + MD + Client IT Head → Go-Live decision based on smoke test results |
| **Unlock users** | `SU10` → mass unlock; communicate go-live to business |

---

## Chapter 7: Run Phase (Hypercare)
### The First 4 Weeks After Go-Live
**Timeline: 3–8 weeks | Who: All roles on reduced engagement**

---

### 7.1 Hypercare Model

Hypercare is intensive post-go-live support. Define the model with the client upfront and bill it separately.

| Week | Support Model | Waddaya Commitment |
|---|---|---|
| **Week 1** | On-site (or online full-day) | BASIS + 1 ABAP + Functional lead available 8 AM – 8 PM, Mon–Sat |
| **Week 2** | On-call | Same team available; 2-hour SLA for critical issues |
| **Week 3–4** | Remote monitoring | Daily status call; 4-hour SLA for critical, next business day for non-critical |
| **Week 5+** | Standard support contract | Transition to normal AMS contract |

---

### 7.2 Common Post-Go-Live Issues and Fixes

| Issue | Likely cause | Fix |
|---|---|---|
| Z-program dumps (ST22) | ATC finding that was missed or not fully fixed | ABAP fixes and transports to PRD immediately |
| Interface failure (EDI/IDOC) | Partner profile or port config not migrated correctly | BASIS + Functional check WE20 / WE21 |
| Performance issues on reports | HANA query not optimised; old SQL still running sequential reads | BASIS runs HANA-specific SQL analysis (DBACOCKPIT) |
| Batch jobs not running | Job definitions lost or step user locked | BASIS checks SM37, SM36 |
| Authorisation errors for users | S/4 changed transaction codes or added new auth objects | Security / BASIS adjust PFCG roles |
| Spool issues / output not printing | Output management changed in S/4 | Functional + BASIS check NACE / BRF+ configuration |

---

### 7.3 Handover to Client

| Deliverable | What it contains | Handed over when |
|---|---|---|
| System Documentation | Final system landscape, SID/instance details, transport routes | Day 1 of Hypercare |
| Runbook (client operations) | How to run daily BASIS activities on S/4HANA | End of Week 2 |
| Known Issues Log | All open issues with resolution status | Weekly during hypercare, final version at exit |
| AMS Contract | Ongoing support terms and SLAs | Before Hypercare ends |

**Done when (Project Exit Criteria):**
- [ ] All Critical and Major defects resolved or formally accepted by client
- [ ] All project documentation handed over
- [ ] Client IT team signed off on knowledge transfer
- [ ] AMS/support contract in place
- [ ] Project closure invoice raised

---

## Appendix A: Quick Reference — Transaction Cheat Sheet

| Transaction | System | What it does | Who uses it |
|---|---|---|---|
| `/SDF/RC_START_CHECK` | ECC | Run SAP Readiness Check | BASIS |
| `ATC` | ECC / S/4 | ABAP Test Cockpit — run custom code checks | ABAP |
| `SPDD` | S/4 (post-SUM) | Dictionary modification adjustment | ABAP |
| `SPAU` | S/4 (post-SUM) | Repository modification adjustment | ABAP |
| `SPAU_ENH` | S/4 (post-SUM) | Enhancement modification adjustment | ABAP |
| `SPAM` | ECC / S/4 | SAP Patch Manager — apply SP/patches | BASIS |
| `SNOTE` | ECC / S/4 | Apply SAP Notes | BASIS |
| `SM51` | ECC / S/4 | Application servers status | BASIS |
| `SMICM` | ECC / S/4 | Internet Communication Manager | BASIS |
| `SM37` | ECC / S/4 | Background job monitor | BASIS |
| `ST22` | S/4 | ABAP dump analysis | ABAP |
| `SE38` / `SE80` | ECC / S/4 | ABAP editor (use ADT for S/4 Quick Fixes) | ABAP |
| `STMS` | ECC / S/4 | Transport Management System | BASIS |
| `DB02` | ECC / S/4 | Database overview (space, tables) | BASIS |
| `DBACOCKPIT` | S/4 | HANA database administration | BASIS |
| `SU10` | S/4 | Mass user lock/unlock | BASIS |
| `WE20` | S/4 | EDI partner profiles (interface check) | Functional / BASIS |
| `NACE` | S/4 | Output condition records | Functional |

---

## Appendix B: Escalation Path

If you are stuck on any step in this cookbook, escalate in this order — do not sit on a problem for more than 4 hours without escalating:

1. **Internal first:** Your ABAP Lead / BASIS Lead (15 mins to respond during work hours)
2. **MD:** If no resolution in 2 hours or if the issue risks a timeline slip
3. **SAP OSS message:** For SUM errors, ATC issues, or S/4HANA product bugs — open a Priority 1 or 2 OSS message via https://support.sap.com with the exact error text, system details, and SUM logs
4. **SAP Community:** For non-critical questions — post at https://community.sap.com with transaction details and error text

---

## Appendix C: Glossary

| Term | Meaning |
|---|---|
| **SUM** | Software Update Manager — the tool that runs the technical conversion |
| **DMO** | Database Migration Option — SUM feature that migrates DB to HANA in the same run |
| **ATC** | ABAP Test Cockpit — automated code analysis tool |
| **SPDD / SPAU** | Post-SUM modification adjustment transactions |
| **ACDOCA** | Universal Journal table in S/4HANA — replaces BSEG and other FI tables |
| **Simplification Item** | An ECC feature that changed or was removed in S/4HANA |
| **Hypercare** | Intensive support period immediately after go-live |
| **Stack.xml** | Software stack file generated by Maintenance Planner — defines what SUM downloads and installs |
| **UAT** | User Acceptance Testing — business users validate the converted system |
| **Cutover** | The technical and business process of switching from ECC to S/4HANA in production |
| **SAP CAL** | SAP Cloud Appliance Library — pre-configured SAP systems on cloud for training |
| **S-User** | SAP user account for support portal, downloads, and OSS messages |

---

*This cookbook follows SAP Activate Methodology. All steps reflect S/4HANA 2022/2023 system conversion procedures. For newer S/4HANA releases, check the Upgrade Guide on SAP Help Portal before beginning.*

*Owner: Waddaya Solution MD | Review: After each completed project to incorporate lessons learned*
