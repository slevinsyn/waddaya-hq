---
diagram: Knowledge Management & AI
journey: J8
version: 3
type: er
date: 2026-03-20
source: Data Dictionary v5
entities: 7
---

## Description

The Knowledge Management & AI domain provides the intelligence layer for the ITSM platform. It stores knowledge articles, known-error database entries, vector embeddings for semantic search, and feedback records for continuous improvement of AI-assisted classification.

**KBCategory** organises knowledge articles into a tenant-scoped hierarchy via a self-referential `parent_id`. Each category has a name and optional description. **KBArticle** is the core content entity with a full lifecycle (Draft → InReview → Published → Retired). Articles carry a title, body, category reference, a `document_type` discriminator (KB, KEDB, or KB_SAP_NOTE), optional tags, an author reference, timestamps, and an `embedding_status` that tracks whether the article has been vectorised (Pending, Done, or Failed).

**KBVersion** provides version history for articles: each version records a version number, a full content snapshot, the creating user, and a timestamp. **KBChunk** splits articles into indexable segments for the pgvector semantic search pipeline. Each chunk records the chunk index, the text content, an optional section heading, a 384-dimensional embedding (all-MiniLM-L6-v2), an active flag, and a tenant_id for RLS.

**KEDBEntry** (Known Error Database) stores error signatures, root cause summaries, workarounds, an optional link back to a J3 ProblemRecord, an optional link to a KBArticle, a pgvector embedding, a document type tag, and a creation timestamp. KEDB entries are surfaced during incident creation to help agents resolve issues faster.

**FeedbackRecord** captures agent feedback on AI-generated suggestions. It uses a polymorphic result reference (`result_id` + `result_type`) to point at KB articles, KEDB entries, SAP Notes, or classification results. Each record stores the user, the feedback decision (Accepted or Rejected), optional free-text notes, and a timestamp.

**HistoricalTicketEmbedding** stores a vector representation of resolved tickets for similarity-based recommendation. Each embedding includes the ticket reference, the category, an optional resolver group reference, a resolution summary, and a tenant_id for RLS.

**Entities (7):** KBArticle, KBVersion, KBCategory, KBChunk, KEDBEntry, FeedbackRecord, HistoricalTicketEmbedding.

**Cross-journey references:**
- KEDBEntry.linked_problem_id → ProblemRecord (J3) — known error to problem linkage
- KEDBEntry.kb_article_id → KBArticle (internal) — KEDB to KB article reference
- HistoricalTicketEmbedding.ticket_id → Ticket (J3) — resolved ticket vectorisation
- HistoricalTicketEmbedding.resolver_group_id → ResolverGroup (J3) — resolution routing data
- FeedbackRecord.user_id → User (J1) — feedback actor
- KBArticle.author_id → User (J1) — article author
- KBVersion.created_by → User (J1) — version author

```mermaid
%% Diagram: J8 Knowledge Management & AI | Journey: J8 | Version: 3
erDiagram
    KBCategory {
        UUID id PK
        UUID tenant_id FK
        VARCHAR name
        UUID parent_id FK "Self-ref hierarchy"
        TEXT description
    }
    KBArticle {
        UUID id PK
        UUID tenant_id FK
        VARCHAR title
        TEXT body
        ENUM status "Draft InReview Published Retired"
        UUID category_id FK
        ENUM document_type "KB KEDB KB_SAP_NOTE"
        TEXT_ARRAY tags
        UUID author_id FK
        TIMESTAMP created_at
        TIMESTAMP updated_at
        ENUM embedding_status "Pending Done Failed"
    }
    KBVersion {
        UUID id PK
        UUID article_id FK
        INTEGER version_number
        TEXT content_snapshot
        UUID created_by FK
        TIMESTAMP created_at
    }
    KBChunk {
        UUID id PK
        UUID article_id FK
        UUID tenant_id FK
        INTEGER chunk_index
        TEXT chunk_text
        VARCHAR section_heading
        VECTOR embedding "384d all-MiniLM-L6-v2"
        BOOLEAN active
        TIMESTAMP created_at
    }
    KEDBEntry {
        UUID id PK
        UUID tenant_id FK
        VARCHAR error_signature
        TEXT root_cause_summary
        TEXT workaround
        UUID linked_problem_id FK "Cross-ref J3"
        UUID kb_article_id FK
        VECTOR embedding "384d pgvector"
        VARCHAR document_type
        TIMESTAMP created_at
    }
    FeedbackRecord {
        UUID id PK
        UUID user_id FK
        UUID tenant_id FK
        UUID result_id "Polymorphic FK"
        ENUM result_type "KB KEDB SAP_NOTE Classification"
        ENUM feedback "Accepted Rejected"
        TEXT notes
        TIMESTAMP created_at
    }
    HistoricalTicketEmbedding {
        UUID id PK
        UUID tenant_id FK
        UUID ticket_id FK
        VECTOR embedding "384d pgvector"
        VARCHAR category
        UUID resolver_group_id FK
        TEXT resolution_summary
        TIMESTAMP created_at
    }

    KBCategory ||--o{ KBArticle : "organizes"
    KBCategory }o--o| KBCategory : "parent"
    KBArticle ||--o{ KBVersion : "versioned"
    KBArticle ||--o{ KBChunk : "chunked"
    KEDBEntry }o--o| ProblemRecord : "linked"
    KEDBEntry }o--o| KBArticle : "references"
    User ||--o{ FeedbackRecord : "provides"
    Ticket ||--o| HistoricalTicketEmbedding : "embedded"
```
