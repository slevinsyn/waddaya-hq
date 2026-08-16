# ADR-006 — Encryption-at-Rest Strategy

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-002 (Path 2 Infrastructure), ADR-003 (PostgreSQL), P0-04 (FTR Security Baseline), P1-17 (Encryption at Rest task)

---

## Context — Why Encryption at Rest Is a Certification Requirement

Both certification gates — SAP ARC and AWS FTR — require evidence that customer data is encrypted at rest. FTR's Data Protection requirements explicitly check for encryption on all data stores (databases, caches, object storage, backups). ARC's Security & Compliance dimension evaluates data protection practices including encryption standards.

Wone-ITSM stores the following sensitive data:

- **Ticket content** — may contain customer business information, error descriptions, screenshots
- **User identity data** — names, emails, role assignments (DPDPA 2023 personal data)
- **SAP system credentials** — stored via SecretService (ADR-002) but at-rest in some form
- **Audit logs** — security-sensitive events including login attempts, role changes, data access
- **KB articles and embeddings** — may contain proprietary customer knowledge
- **SLA and billing data** — commercial terms, usage metrics, invoice records

Unencrypted data stores are the **second most common FTR failure pattern** per the Research Dossier. This is not optional.

---

## Decision

All data at rest is encrypted across every deployment path. The encryption mechanism varies by deployment path and data store, but the principle is absolute: **zero unencrypted data stores in any environment, including development.**

---

## Encryption by Deployment Path and Data Store

### Path 1 — BTP

| Data Store | Encryption Method | Key Management | Notes |
| --- | --- | --- | --- |
| PostgreSQL (BTP Hyperscaler) | BTP-managed — encrypted by the underlying cloud provider (AWS RDS / Azure) | Cloud provider managed keys | Transparent to application. No action required beyond provisioning. |
| Redis (BTP if available, or self-managed) | BTP-managed or TLS + encrypted volume | Cloud provider managed | Verify encryption is enabled in service instance parameters. |
| BTP Credential Store | BTP-managed encryption | SAP-managed keys | Encryption is inherent to the service. |
| BTP Audit Log Service | BTP-managed encryption | SAP-managed keys | Encryption is inherent to the service. |
| Backups | BTP-managed automated backups inherit encryption from the source database | Cloud provider managed | No separate backup encryption step needed. |

**Path 1 summary:** BTP manages encryption for all its native services. Waddaya's responsibility is limited to verifying encryption is enabled (not assumed) during provisioning and documenting evidence for ARC submission.

### Path 2 — VPS (Office Servers, Hetzner, DigitalOcean)

| Data Store | Encryption Method | Key Management | Notes |
| --- | --- | --- | --- |
| PostgreSQL | LUKS full-disk encryption on the data volume | Master key stored in OS keyring, passphrase required at boot | LUKS encrypts the entire partition where PostgreSQL data files reside. Transparent to PostgreSQL — no application changes. |
| Redis | LUKS (same encrypted volume) + TLS for in-transit | Same LUKS volume encryption | Redis data directory lives on the encrypted volume. TLS configured for client connections. |
| Backup files (pg_basebackup output) | GPG encryption before upload to S3 or off-site storage | GPG key pair — private key stored offline, public key on server | Backup script: `pg_basebackup | gpg --encrypt --recipient <key-id> > backup.gpg`. Encrypted before leaving the server. |
| `.env.vault` (secrets file) | AES-256 encryption via `sops` or `age` | Master key in OS keyring | Per ADR-002, Path 2 secrets are stored encrypted at rest. |
| Docker volumes | Inherit LUKS encryption from the host volume | Same LUKS partition | Docker data directory must be on the encrypted volume. |

**Path 2 VPS summary:** LUKS provides full-disk encryption. Every data store lives on the encrypted partition. Backups are additionally encrypted (GPG) before any off-site transfer. Key management is manual (passphrase at boot) — acceptable for the small number of VPS instances expected in early deployment.

### Path 2 — AWS Production

| Data Store | Encryption Method | Key Management | Notes |
| --- | --- | --- | --- |
| PostgreSQL (RDS) | RDS encryption via AWS KMS | Customer-managed KMS key (CMK) created in P0-04 | Enabled at instance creation. Cannot be added retroactively — must be set from the start. |
| Redis (ElastiCache) | At-rest encryption + in-transit encryption (TLS) | AWS-managed keys (default) or CMK | Both at-rest and in-transit must be enabled explicitly in the ElastiCache parameter group. |
| S3 buckets | SSE-KMS (Server-Side Encryption with KMS) as default bucket encryption | Same CMK or dedicated S3 key | Set as default encryption on every bucket. Applies to backups, SBOM artifacts, deployment logs. |
| EBS volumes | EBS encryption via KMS | Same CMK | All EBS volumes attached to EC2/ECS instances must be encrypted. |
| Backup files | RDS automated backups inherit encryption from the source database. Manual snapshots encrypted via KMS. | Same CMK | No separate encryption step needed for RDS backups. S3-stored backups encrypted by SSE-KMS. |

**Path 2 AWS summary:** AWS KMS provides centralised key management. A single Customer-Managed Key (CMK) created in P0-04 is used across all data stores. Terraform modules (ADR-008, P0-05) must enforce encryption in every resource definition — no resource should be deployable without encryption.

---

## In-Transit Encryption

While this ADR focuses on at-rest encryption, in-transit encryption is equally required by both FTR and ARC:

| Connection | Encryption | Minimum Standard |
| --- | --- | --- |
| Browser → NGINX/ALB | TLS | TLS 1.2 (TLS 1.0 and 1.1 disabled) |
| NGINX → CAP application | TLS or localhost-only | If same host, localhost is acceptable. If separate hosts, TLS required. |
| CAP → PostgreSQL | TLS | `sslmode=require` in connection string |
| CAP → Redis | TLS | `tls: true` in Redis client config |
| CAP → SAP system (RFC/HTTP) | TLS or SNC | RFC over SNC preferred. HTTP over TLS required. |
| Backup transfer → S3 | TLS | AWS SDK enforces TLS by default |

---

## Key Rotation Policy

| Key Type | Rotation Frequency | Method |
| --- | --- | --- |
| AWS KMS CMK | Annual (automatic rotation enabled) | KMS automatic rotation — previous key versions retained for decryption |
| LUKS master key | Annual (manual) | Re-encrypt volume with new key during planned maintenance window |
| GPG backup key | Annual (manual) | Generate new key pair, re-encrypt most recent backup set, archive old private key securely |
| TLS certificates | 90 days (Let's Encrypt auto-renewal) | Certbot handles renewal automatically. Monitor for expiry via Uptime Kuma. |
| Application secrets | On compromise or annual, whichever is sooner | Rotate via SecretService interface. No application restart required (Path 1 via BTP Credential Store; Path 2 via `.env.vault` reload). |

---

## Constraints and Known Limitations

**RDS encryption cannot be enabled after instance creation.**
If an RDS instance is created without encryption and data is loaded, the only way to encrypt it is to create an encrypted snapshot and restore to a new encrypted instance. The Terraform modules (P0-05) must enforce encryption from the first `terraform apply`. This is non-negotiable.

**LUKS requires passphrase at boot.**
VPS servers encrypted with LUKS require manual passphrase entry when the server restarts. For office development servers, this is acceptable. For customer-facing VPS deployments, this means unattended reboots will leave the server offline until someone enters the passphrase. Mitigation: configure monitoring (P1-14) to alert immediately on server unreachable, and document the unlock procedure in the operational runbook (P2-10).

**Development environments should also be encrypted.**
The office servers used for DEV and STAGING store real (test) data structures. While the data is synthetic, the encryption-everywhere principle should apply to prevent accidental habits of deploying to unencrypted environments. LUKS on office servers is the minimum.

---

## Consequences

**Positive:**

- Zero unencrypted data stores across all deployment paths — FTR Data Protection requirement satisfied
- ARC Security & Compliance dimension has clear encryption evidence
- KMS centralises key management for the AWS path — single CMK, consistent rotation
- LUKS provides transparent encryption for the VPS path — no application changes needed
- Backups are encrypted before any off-site transfer — defence in depth

**Negative / Trade-offs:**

- LUKS passphrase at boot adds manual step to VPS server recovery (documented in runbook)
- KMS CMK incurs minor AWS cost (~$1/month per key + per-request charges)
- Annual key rotation requires planned maintenance — must be scheduled
- RDS encryption-at-creation constraint requires discipline in Terraform modules — no "encrypt later"

---

## Next Steps

- P0-04 (FTR Security Baseline) creates the AWS KMS CMK
- P0-05 (IaC — Terraform) enforces encryption on every resource definition
- P1-17 (Encryption at Rest) implements encryption on all data stores per this ADR
- P2-10 (Operational Runbooks) includes LUKS unlock procedure and KMS key rotation procedure
- P1-15 (ARC/FTR Evidence Assembly) exports encryption evidence for both submissions
