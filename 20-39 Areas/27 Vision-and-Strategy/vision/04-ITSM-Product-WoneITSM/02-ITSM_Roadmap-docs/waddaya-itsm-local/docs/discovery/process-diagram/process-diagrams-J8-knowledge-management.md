# Wone-ITSM — Process Diagrams: J8 Knowledge Management

**Product:** Wone-ITSM BTP Marketplace Application
**Company:** Waddaya Solutions
**Date:** 2026-03-20
**Journey:** J8 — Knowledge Management
**Scope:** KB article lifecycle (draft → review → publish → embed → retire), semantic search flow (pgvector)
**Task IDs:** P1-16

---

## Conventions

**Path-Agnostic Service Names (ADR-002):** All diagrams use interface names rather than BTP-specific service names.

| Interface Name | Path 1 Implementation | Path 2 Implementation |
|---|---|---|
| SecretService | BTP Credential Store REST API | Encrypted .env.vault decrypted at startup with master key from OS keyring |
| AuditService | BTP Audit Log Service via @sap/audit-logging (tamper-proof, SAP-managed) | PostgreSQL audit_log table, insert-only DB user, SHA-256 hash chain (tamper-evident) |
| DestinationService | BTP Destination Service + Cloud Connector | Self-managed sap_destinations table, credentials via SecretService |

**Canonical Roles (P1-09):** WaddayaPlatformAdmin, TenantAdmin, Admin, TeamLead, Agent, EndUser.

> Full conventions and cross-journey index: [process-diagrams-INDEX.md](process-diagrams-INDEX.md)

---
## 18. J8 Knowledge Management — Article Lifecycle and Search

---
diagram: Knowledge Management
journey: J8
version: 3
type: process
tasks: P1-16
---

### Description

Two parallel processes that together form the Knowledge Management system.

**Article Lifecycle (Diagram 18a):** An Agent creates a KB article, which enters Draft status. The agent submits it for review. A TeamLead reviews and approves or rejects. Rejected articles return to Draft with feedback. Approved articles are Published, which triggers two parallel outcomes: the article becomes available for search, and the embedding pipeline is triggered asynchronously via BullMQ.

The embedding pipeline splits the article into chunks (KBChunk entity: chunk_index, chunk_text, section_heading), generates 384-dimension vector embeddings using the all-MiniLM-L6-v2 model, and updates the embedding_status field (KBArticle.embedding_status ENUM: Pending, Done, Failed). On success, embeddings are stored in pgvector (ADR-003: pgvector stores vectors alongside relational data in the same PostgreSQL instance — a separate vector database like Pinecone or Weaviate was explicitly rejected). On failure, the article is marked as Failed and is visible on the pipeline status dashboard at /knowledge/pipeline-status for retry.

When an article is retired (by a TeamLead or TenantAdmin), it is removed from search results by setting KBChunk.active = false on all associated chunks.

**Semantic Search (Diagram 18b):** A user submits a search query. The query text is converted to a vector embedding using the same all-MiniLM-L6-v2 model. A similarity search runs against pgvector, with an optional document_type filter (KB, KEDB, SAP_NOTE per P1-16). Relevant chunks are retrieved, results and suggestions are returned to the user, and the system also matches against KEDB entries to suggest known errors and solutions.

**Connection between the two flows:** The pgvector store populated by the Article Lifecycle is the same store queried by the Semantic Search flow. Vectors produced by the embedding pipeline become available for similarity search — this is why the embedding pipeline exists.

**Diagram 18a — Article Lifecycle:**

```mermaid
%% Diagram: KB Article Lifecycle | Journey: J8 | Version: 3
flowchart TD
    subgraph Authoring["Article Authoring"]
        A(["Agent Creates\nArticle"]) --> B["Draft"]
        B --> C["Submit for\nReview"]
        C --> D{"Approved?\n(by TeamLead)"}
        D -->|"No"| B
    end

    subgraph Publishing["Publishing and Embedding"]
        D -->|"Yes"| E["Published"]
        E --> F["Available for\nSearch"]
        E --> G["Trigger Embedding\nPipeline (BullMQ)"]
        G --> H["Split Into\nChunks"]
        H --> I["Generate Embeddings\n(all-MiniLM-L6-v2)"]
        I --> J{"Update\nEmbedding Status"}
        J -->|"Success"| K[("Store in\npgvector")]
        J -->|"Failed"| L["Mark Failed"]
    end

    subgraph Retirement["Article Retirement"]
        F --> M(["Retired\n(KBChunk.active = false)"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    classDef decision fill:#f0f0f0,stroke:#333,stroke-width:1px,color:#1a1a1a
    class G,I,J highlight
    class D,J decision
```

**Diagram 18b — Semantic Search Flow:**

```mermaid
%% Diagram: KB Semantic Search | Journey: J8 | Version: 3
flowchart TD
    subgraph Search["Semantic Search Flow"]
        A(["User Search\nQuery"]) --> B["Convert Query\nto Embedding"]
        B --> C["Similarity Search\n(pgvector)"]
        C --> D["Filter by\ndocument_type"]
        D --> E["Retrieve Relevant\nChunks"]
        E --> F["Return Results\n+ Suggestions"]
        F --> G["Match With\nKEDB Entries"]
        G --> H(["Suggest Known\nErrors / Solutions"])
    end

    classDef default fill:#f9f9f9,stroke:#333,stroke-width:1px,color:#1a1a1a
    classDef highlight fill:#e8e8e8,stroke:#111,stroke-width:2px,color:#1a1a1a
    class B,C highlight
```

---


---

## Cross-Reference

| Task ID | Feature | Diagram(s) in this file |
|---------|---------|------------------------|
| P1-16 | Knowledge Management — AI-Ready with Embedding Pipeline | 18a, 18b |

## Related Journey Files

- KEDB auto-suggest during incident creation → see [J3 Incident Lifecycle](process-diagrams-J3-incident-lifecycle.md)
- Phase 2: AI Ticket Classification (P2-03) uses RAG from this pipeline
- Phase 4: SAP Note Auto-Suggestion (P4-03) adds SAP_NOTE as a document_type in this pipeline
