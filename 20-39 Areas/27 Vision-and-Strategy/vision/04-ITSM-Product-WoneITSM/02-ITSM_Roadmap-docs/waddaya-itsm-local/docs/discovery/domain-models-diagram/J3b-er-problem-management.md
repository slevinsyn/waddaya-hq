---
diagram: Problem Management
journey: J3
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 2
split: 2 of 2
continues_from: J3a-er-incident-operations.md
---

## Description

The Problem Management diagram models the entities that support root cause analysis and known-error tracking. This is the continuation of J3a (Incident Operations).

A **ProblemRecord** is created when multiple incidents share a common underlying cause. It holds a title, a status lifecycle (Open → UnderRCA → KnownError → Closed), an array of linked incident IDs, and a cross-domain reference to a CMDB configuration item. Problem records do not have an `assigned_to` field; assignment is handled at the resolver-group level in J3a.

**RootCauseAnalysis** is a one-to-one companion to a ProblemRecord. It captures the identified root cause, an optional workaround (for Known Error status), an optional permanent fix description, and a completion timestamp. When a workaround is documented, the linked problem record transitions to KnownError status, and the workaround is propagated to the J8 KEDB for agent self-service.

**Entities (2):** ProblemRecord, RootCauseAnalysis.

**Continues from:** `J3a-er-incident-operations.md` (Ticket, Comment, ChangeLog, ResolverGroup, Team, Department, Priority, EscalationRule, ClassificationResult).

**Cross-journey references:**
- ProblemRecord.ci_id → SAPSystem / BusinessService (CMDB) — affected configuration item
- ProblemRecord.linked_incident_ids → Ticket (J3a) — incident linkage
- RootCauseAnalysis workaround propagates to KEDBEntry (J8)
- KEDBEntry.linked_problem_id → ProblemRecord (J8 → J3b)

```mermaid
%% Continues from: J3a Incident Operations
%% Diagram: J3b Problem Management | Journey: J3 | Version: 3
erDiagram
    ProblemRecord {
        UUID id PK
        UUID tenant_id FK
        VARCHAR title
        ENUM status "Open UnderRCA KnownError Closed"
        UUID_ARRAY linked_incident_ids "Ticket ID references"
        UUID ci_id FK "Cross-ref CMDB"
        TIMESTAMP created_at
    }
    RootCauseAnalysis {
        UUID id PK
        UUID problem_id FK
        TEXT root_cause
        TEXT workaround
        TEXT permanent_fix
        TIMESTAMP completed_at
    }

    ProblemRecord ||--|| RootCauseAnalysis : "analyzed"
```
