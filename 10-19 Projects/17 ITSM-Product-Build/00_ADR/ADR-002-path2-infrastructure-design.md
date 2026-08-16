# ADR-002 — Path 2 Infrastructure Design

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-001 (Identity Normalisation Layer), ADR-005 (PostgreSQL RLS)

---

## Context — Why This Decision Exists

ADR-001 established the two-path customer model and the Identity Normalisation Layer. That decision deliberately deferred one critical question: **how does the full infrastructure stack work for Path 2 customers who cannot or will not adopt SAP BTP native services?**

Path 1 customers get SAP IAS, XSUAA, BTP Destination Service, BTP Credential Store, BTP Audit Log Service, and Fiori Launchpad — all managed by SAP within BTP subaccounts. The infrastructure story is straightforward because SAP provides it.

Path 2 customers have none of this. They need:

- An identity provider (solved: Keycloak, per ADR-001)
- A secrets management approach (BTP Credential Store is unavailable)
- An audit logging mechanism (BTP Audit Log Service is unavailable)
- SAP system connectivity (BTP Destination Service is unavailable — Cloud Connector must work differently)
- A deployment target (BTP Cloud Foundry runtime is unavailable)
- A monitoring and observability approach

Every BTP-native service consumed in Path 1 must have a documented Path 2 equivalent. Without this, the codebase will accumulate `if (path === 1)` branching that makes every feature delivery more complex and every bug harder to reproduce.

---

## The Problem — BTP Service Dependencies

The following BTP services are consumed in Path 1. Each requires a Path 2 alternative:

| BTP Service | Path 1 Function | Path 2 Gap |
| --- | --- | --- |
| SAP IAS + XSUAA | Identity + authorisation | Keycloak (decided in ADR-001) |
| BTP Destination Service | SAP system connectivity, credential resolution at runtime | No equivalent — must self-manage connections |
| BTP Credential Store | Secrets management — API keys, DB passwords, SMTP creds | No equivalent — secrets must live somewhere |
| BTP Audit Log Service | Tamper-proof security event logging | No equivalent — must self-host audit trail |
| Cloud Foundry Runtime | Application hosting | No equivalent — must self-host |
| Fiori Launchpad | Application shell + tile-based navigation | Not available (accepted constraint from ADR-001) |

---

## Options Evaluated

### Option A — Mirror Every BTP Service With an Open-Source Equivalent

Replace each BTP service one-to-one: HashiCorp Vault for Credential Store, Fluentd + Elasticsearch for Audit Log, a custom destination registry for SAP connectivity.

**Why rejected:** This creates a parallel infrastructure stack that is expensive to maintain, requires DevOps expertise that Path 2 customers (budget-constrained by definition) are unlikely to have, and turns every infrastructure decision into two decisions. The maintenance burden compounds with every new BTP service consumed in Path 1.

### Option B — Abstract All Infrastructure Behind Service Interfaces (Selected)

Define internal service interfaces for secrets management, audit logging, and SAP connectivity. Path 1 implementations call BTP services. Path 2 implementations use lightweight self-hosted alternatives. The application code calls the interface — never the implementation directly.

**Why selected:** This is the same pattern as the INL — a clean seam between the application and its infrastructure dependencies. It keeps the codebase unified while allowing infrastructure to vary per deployment path. The abstractions are thin (not framework-level) and each has exactly two implementations.

### Option C — Require All Path 2 Customers to Self-Host BTP

Use SAP BTP as a mandatory dependency even for Path 2, but with reduced services (no IAS, no Fiori).

**Why rejected:** This defeats the entire purpose of Path 2. BTP subscription costs make the product inaccessible to the affordability segment. Path 2 exists precisely because these customers cannot adopt BTP.

---

## Decision

We will implement **thin service abstraction interfaces** for all BTP-dependent infrastructure services. Each interface has exactly two implementations: one BTP-native (Path 1) and one self-hosted (Path 2). The application always calls the interface.

---

## Architecture — Path 2 Service Map

| Service Interface | Path 1 Implementation | Path 2 Implementation |
| --- | --- | --- |
| `IdentityService` | SAP IAS + XSUAA → INL | Keycloak → INL |
| `SecretService` | BTP Credential Store REST API | Environment variables loaded from encrypted `.env.vault` file on server, decrypted at startup with a master key stored in OS keyring. **Not** a full vault — just encrypted-at-rest env vars with controlled access. |
| `AuditService` | BTP Audit Log Service via `@sap/audit-logging` | PostgreSQL `audit_log` table with insert-only DB user (no UPDATE, no DELETE grants). Separate from application DB user. Tamper-evidence via hash chain (each entry includes SHA-256 hash of previous entry). |
| `DestinationService` | BTP Destination Service + Cloud Connector | Self-managed destination registry in PostgreSQL `sap_destinations` table. Credentials stored via `SecretService`. SAP connectivity via direct RFC/HTTP (customer provides network path — VPN, Cloud Connector standalone, or direct IP). |
| `HostingRuntime` | BTP Cloud Foundry | Docker Compose on VPS (dev/staging) or Kubernetes/K3s on AWS (production). Deployed via P2-06 onboarding CLI. |
| `MonitoringService` | BTP (limited) + custom | Uptime Kuma + Prometheus + Grafana (all self-hosted, all free). Extended to CloudWatch for AWS production path. |

---

## Path 2 Deployment Topology

```
┌─────────────────────────────────────────────────────────────┐
│                     VPS / AWS Instance                      │
│                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │  NGINX      │  │  Keycloak   │  │  Uptime Kuma        │ │
│  │  (reverse   │  │  (OIDC      │  │  + Prometheus        │ │
│  │   proxy)    │  │   provider) │  │  + Grafana           │ │
│  └──────┬──────┘  └──────┬──────┘  └─────────────────────┘ │
│         │                │                                   │
│  ┌──────▼────────────────▼──────┐  ┌──────────────────────┐ │
│  │  CAP Application (Node.js)  │  │  BullMQ Workers      │ │
│  │  + INL middleware            │  │  (async jobs)        │ │
│  │  + React frontend            │  │                      │ │
│  └──────────────┬───────────────┘  └──────────┬───────────┘ │
│                 │                              │             │
│  ┌──────────────▼──────────────────────────────▼───────────┐ │
│  │  PostgreSQL          │  Redis                           │ │
│  │  (app data + audit)  │  (cache + BullMQ)                │ │
│  └──────────────────────┴──────────────────────────────────┘ │
│                                                             │
│              Customer SAP System (RFC/HTTP)                  │
│              ← VPN / Cloud Connector / Direct →              │
└─────────────────────────────────────────────────────────────┘
```

---

## SAP Connectivity for Path 2

This is the most nuanced aspect of Path 2. Path 1 customers use BTP Destination Service + Cloud Connector — SAP manages the tunnel. Path 2 customers must provide their own network path to their SAP system.

Three connectivity options for Path 2 customers:

| Option | How It Works | Customer Responsibility |
| --- | --- | --- |
| Direct IP / VPN | Customer exposes SAP system via VPN tunnel or direct IP with firewall rules | Customer manages VPN/firewall. Wone-ITSM connects via configured hostname + port. |
| SAP Cloud Connector (standalone) | Customer installs Cloud Connector on their network, configured to expose RFC/HTTP endpoints to the Wone-ITSM VPS IP | Customer installs and maintains Cloud Connector. Wone-ITSM connects to Cloud Connector's exposed endpoint. |
| SAP Integration Suite (if available) | Customer routes through PI/PO or Integration Suite APIs | Customer manages integration middleware. Wone-ITSM calls the exposed API endpoint. |

The `DestinationService` interface in Path 2 stores the connection configuration (hostname, port, auth type, credentials reference) in the `sap_destinations` table and resolves it at runtime — functionally equivalent to what BTP Destination Service does, but self-managed.

---

## Constraints and Known Limitations

**Path 2 audit log is tamper-evident, not tamper-proof.**
BTP Audit Log Service provides true tamper-proof logging (SAP-managed, customer cannot modify). The Path 2 PostgreSQL hash-chain approach is tamper-evident (modification is detectable) but not tamper-proof (a sufficiently privileged DB admin could theoretically rebuild the hash chain). This is an accepted trade-off. For customers who require true tamper-proof audit logging, Path 1 is the recommended deployment.

**Path 2 secrets management is simpler than Path 1.**
Encrypted `.env.vault` is not HashiCorp Vault. It does not provide dynamic secrets, rotation APIs, or lease management. It provides encryption at rest for static secrets. For the target Path 2 customer profile (cost-constrained, smaller team), this is adequate. If a Path 2 customer outgrows this model, they can adopt Vault independently — the `SecretService` interface supports additional implementations.

**Path 2 SAP connectivity requires customer-side network configuration.**
Unlike Path 1 where Cloud Connector is managed within the BTP trust boundary, Path 2 requires the customer to provide and maintain the network path. This must be clearly communicated during sales and covered in the onboarding CLI (P2-06) validation steps.

---

## Consequences

**Positive:**

- Application codebase remains unified — no `if (path === 1)` branching in business logic
- Service interfaces are thin and independently testable
- Path 2 infrastructure is entirely self-hosted with free/open-source tooling — no licensing cost
- New BTP services consumed in future phases only require adding a Path 2 implementation to the corresponding interface — not restructuring the application
- Pattern is consistent with ADR-001 (INL) — same architectural principle applied at the infrastructure layer

**Negative / Trade-offs:**

- Six service interfaces to build and maintain (though each is thin — typically <200 lines)
- Path 2 audit logging is tamper-evident, not tamper-proof
- Path 2 secrets management is less sophisticated than BTP Credential Store
- SAP connectivity for Path 2 has higher onboarding friction (customer must provide network path)
- Two deployment topologies to test and support

---

## Next Steps

- P1-04 (Destination Service) must implement the `DestinationService` interface with both Path 1 and Path 2 implementations
- P1-11 (Credential Store) must implement the `SecretService` interface with both implementations
- P1-12 (Audit Log) must implement the `AuditService` interface with both implementations
- P2-06 (Onboarding CLI) must validate Path 2 infrastructure prerequisites during onboarding
- ADR-006 (Encryption-at-Rest) must cover encryption requirements for Path 2 self-hosted data stores
