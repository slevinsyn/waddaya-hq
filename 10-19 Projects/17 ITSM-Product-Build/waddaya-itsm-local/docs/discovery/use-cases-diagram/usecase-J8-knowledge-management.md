---
document: Wone-ITSM — J8 Knowledge Management Use Case Diagrams
journey: J8
version: 1
type: use-case
date: 2026-03-23
authority: Task Board v6, P1-07, P1-16
---

# J8 — Knowledge Management

> **Canonical roles used:** Agent, TeamLead, TenantAdmin, EndUser, System
> **External systems:** None (embedding pipeline is entirely internal)
> **Related journeys:** J3 (KB suggestions during incident creation, KEDB auto-suggest), J3-Problem (KEDB entries created from problem records)
> **Cross-reference:** See [`usecase-diagrams-index.md`](./usecase-diagrams-index.md) for the canonical role model and diagram conventions.

---

## J8-A: Article Lifecycle & Search

### Description

Covers the KB article lifecycle and search capabilities. Agent creates KB articles in Draft status, edits content, and views version history for change tracking. When ready, Agent submits the article for review, transitioning it to In Review status. TeamLead approves and publishes the article (In Review → Published), making it searchable and visible to all users. TeamLead or TenantAdmin can retire articles that are no longer relevant (Published → Retired). EndUser and Agent search the knowledge base using pgvector-powered semantic search via the all-MiniLM-L6-v2 embedding model — search supports filtering by document type (KB articles, KEDB entries, SAP Notes). Users browse articles by list or by category, view individual articles, and provide feedback (Accepted/Rejected + notes). Agent views KEDB entries through a filtered KB view.

### Actors

- **Agent** — creates/edits articles, views versions, submits for review, searches KB, browses articles/categories, views KEDB entries, provides feedback
- **TeamLead** — approves and publishes, retires articles
- **TenantAdmin** — retires articles
- **EndUser** — searches KB, browses articles/categories, views articles, provides feedback

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Create KB Article | Agent | /knowledge/create | P1-16 |
| 2 | Edit Article | Agent | /knowledge/:articleId/edit | P1-16 |
| 3 | View Article Versions | Agent | /knowledge/:articleId/versions | P1-16 |
| 4 | Submit for Review | Agent | /knowledge/:articleId/edit | P1-16 |
| 5 | Approve & Publish | TeamLead | /knowledge/:articleId/edit | P1-16 |
| 6 | Retire Article | TeamLead, TenantAdmin | /knowledge/:articleId/edit | P1-16 |
| 7 | Search Knowledge Base (Semantic) | EndUser, Agent | /knowledge/search | P1-16 |
| 8 | Browse Articles | EndUser, Agent | /knowledge/articles | P1-16 |

```mermaid
%% Diagram: J8-A Article Lifecycle & Search | Journey: J8 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    AG(["Agent"])
    TL(["TeamLead"])
    EU(["EndUser"])

    subgraph WoneITSM ["Wone-ITSM"]
        subgraph Lifecycle ["Article Lifecycle"]
            UC1["Create\nKB Article"]
            UC2["Edit Article"]
            UC3["View Article\nVersions"]
            UC4["Submit\nfor Review"]
            UC5["Approve\n& Publish"]
            UC6["Retire Article"]
        end
        UC7["Search Knowledge\nBase (Semantic)"]
        UC8["Browse Articles"]
    end

    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC7
    AG --> UC8
    TL --> UC5
    TL --> UC6
    EU --> UC7
    EU --> UC8
```

---

## J8-B: Feedback, Embedding Pipeline & Administration

### Description

Covers article feedback, the AI embedding pipeline, KEDB integration, and KB administration. EndUser and Agent provide feedback on articles (Accepted or Rejected with notes), feeding into article quality metrics. Agent and TenantAdmin view embedding status per article (chunk count, embedding generation status, last indexed timestamp). TenantAdmin monitors the overall pipeline health (articles pending embedding, failed jobs, total vector count, system health). On article publish, the system chunks the content into semantically meaningful segments, generates embeddings using all-MiniLM-L6-v2 via a BullMQ worker, and stores the resulting vectors in pgvector. The auto-suggest KEDB feature extends incident creation (J3) by performing semantic search against KEDB entries to suggest known errors. TenantAdmin manages KB categories (create, rename, archive).

### Actors

- **EndUser** — provides feedback on articles
- **Agent** — provides feedback, views embedding status, views KEDB entries, browses categories, views articles
- **TenantAdmin** — views embedding status, views pipeline status, manages KB categories
- **System** (inside boundary) — chunks content, generates embeddings, stores vectors, auto-suggests KEDB

### Use Cases

| # | Use Case | Actor(s) | Nav Route | Task ID |
|---|----------|----------|-----------|---------|
| 1 | Browse Categories | EndUser, Agent | /knowledge/categories | P1-16 |
| 2 | View KEDB Entries | Agent | /knowledge/kedb | P1-07, P1-16 |
| 3 | View Article | EndUser, Agent | /knowledge/:articleId/view | P1-16 |
| 4 | Provide Feedback on Article | EndUser, Agent | /knowledge/:articleId/feedback | P1-16 |
| 5 | View Embedding Status | Agent, TenantAdmin | /knowledge/:articleId/embedding-status | P1-16 |
| 6 | View Pipeline Status | TenantAdmin | /knowledge/pipeline-status | P1-16 |
| 7 | Manage KB Categories | TenantAdmin | /knowledge/categories | P1-16 |
| 8 | Auto-Suggest KEDB on Incident | System | — | P1-07, P1-16 |
| 9 | Chunk Content | System | — | P1-16 |
| 10 | Generate Embeddings | System | — | P1-16 |
| 11 | Store Vectors in pgvector | System | — | P1-16 |

```mermaid
%% Diagram: J8-B Feedback, Embedding Pipeline & Admin | Journey: J8 | Version: 1
flowchart LR
    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a

    EU(["EndUser"])
    AG(["Agent"])
    TA(["TenantAdmin"])

    subgraph WoneITSM ["Wone-ITSM"]
        UC1["Browse\nCategories"]
        UC2["View\nKEDB Entries"]
        UC3["View Article"]
        UC4["Provide Feedback\non Article"]
        UC5["View Embedding\nStatus"]
        UC6["View Pipeline\nStatus"]
        UC7["Manage KB\nCategories"]
        UC8["Auto-Suggest KEDB\non Incident"]
    end

    EU --> UC1
    EU --> UC3
    EU --> UC4
    AG --> UC1
    AG --> UC2
    AG --> UC3
    AG --> UC4
    AG --> UC5
    TA --> UC5
    TA --> UC6
    TA --> UC7
```

> **Embedding pipeline chain:** On article publish → «include» Chunk Content → «include» Generate Embeddings (all-MiniLM-L6-v2 via BullMQ worker) → «include» Store Vectors in pgvector. Auto-Suggest KEDB on Incident is an «extend» from Create Incident (J3-A) that performs semantic search against KEDB-typed vectors.

---

## J8 Use Case Summary

| Diagram | Use Cases | Primary Actors |
|---|---|---|
| J8-A: Article Lifecycle & Search | 8 | Agent, TeamLead, EndUser |
| J8-B: Feedback, Embedding Pipeline & Admin | 11 | EndUser, Agent, TenantAdmin, System |
| **Total** | **19** | |
