# Tag glossary

Applied via `tag` (Homebrew) / raw xattr, not Finder GUI. Rule: tag only when you'd honestly look for it from
two different JD numbers — most folders correctly have zero tags. Log every tag here before using it; an
undocumented tag gets misspelled the second time and stops matching.

| Tag | Color | Connects |
|---|---|---|
| `#rai-group` | Red | `10-19 Projects/11 Rai-Fiori-Quote-Fix`, `10-19 Projects/16 Rai-MSA-SOW-Drafting`, `20-39 Areas/21 Rai-Group-Account`, `07-WorkStation/WADDAYA/SAP-Clients/RaiGroup/Quotation-Approval` |
| `#dpl` | Blue | `10-19 Projects/14 DPL-Complast-ByD-Proposal` |
| `#aws` | Orange | `20-39 Areas/22 AWS-Practice` |
| `#sap-rise` | Purple | `20-39 Areas/23 SAP-RISE-Practice` |
| `#active` | Yellow | `20-39 Areas/24 Delivery-Ops`, `20-39 Areas/27 Vision-and-Strategy` — live work sitting outside Projects |
| `#itsm` | Green | `10-19 Projects/17 ITSM-Product-Build`, `.../vision/04-ITSM-Product-WoneITSM`, `07-WorkStation/WADDAYA/waddaya-itsm` — the plan/build/code split across three homes |
| `#obv` | Gray | `10-19 Projects/12 SAP-OBV-Build`, `.../vision/05-OBV-Monitoring-and-Transport-Pricing` |
| `#propogen` | None | `10-19 Projects/13 PropoGen-Build`, `07-WorkStation/WADDAYA/PropoGen` |
| `#sap-conversions` | None | `40-59 Resources/41 Waddaya-KB`, `.../vision/06-SAP-Conversions-Practice` |
| `#invoice` | — | **Reserved, not yet in use.** No invoice files exist yet — apply when client invoices start getting filed. |

All 7 Finder colors are now spoken for by the first 6 tags (7 slots, 6 used, `Gray` still free if a 7th
colored tag is ever needed). `#propogen` and `#sap-conversions` are name-only (no free color left) — they
still work for search/sidebar/`mdfind`, just without a colored dot.

**Not tagged, deliberately** — each has exactly one home, so a tag would add filing overhead for no retrieval
benefit: `12`(content)/`15`/`16`(paperwork itself), `20-39 Areas/25 HR-and-Finance`, `26 Internal-Management`,
`40-59 Resources/42 Frameworks`, `43 Standard-Documents`, `44 Media-Assets`, `45 SAP-Incident-Taxonomy`,
`46 Company-Legal`, and everything in `60-99 Archive/`.

**Retrieval**: `mdfind "tag:rai-group"` from Terminal, or Finder sidebar → click the tag, or `Cmd+F` → `tag:name`.
