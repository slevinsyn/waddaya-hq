# ADR-007 — Disaster Recovery Strategy

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-003 (PostgreSQL), ADR-006 (Encryption-at-Rest), P1-18 (Backup & DR task)

---

## Context — Why DR Must Be Decided Before Code

AWS FTR's Reliability pillar requires a documented Disaster Recovery plan with defined RTO (Recovery Time Objective) and RPO (Recovery Point Objective). SAP ARC's Software Lifecycle Management dimension evaluates operational resilience. Both certifications ask the same core question: **if the system fails catastrophically, how fast can it be restored, and how much data is lost?**

The answer is different for each deployment path. BTP-managed services have built-in redundancy. Self-hosted VPS has none unless explicitly configured. AWS production infrastructure can be designed for high availability but only if the Terraform modules (ADR-008) build it in from the start.

Defining DR after the system is built means retrofitting backup procedures, discovering unprotected data stores, and scrambling to document recovery procedures — the exact failure pattern the ARC/FTR Research Dossier warns about.

---

## Decision

We define three DR tiers corresponding to our three deployment contexts. Each tier has explicit RTO and RPO targets that match the operational reality and customer expectations for that context.

---

## DR Tiers

### Tier 1 — Development / Staging (Office Servers)

These are not customer-facing. Data loss is inconvenient, not catastrophic.

| Parameter | Target |
| --- | --- |
| RTO | 24 hours |
| RPO | 24 hours |
| Backup frequency | Daily — pg_dump at 02:00 local time via cron |
| Backup destination | Local second disk + weekly upload to S3 (encrypted, per ADR-006) |
| Restoration procedure | Restore from pg_dump to fresh PostgreSQL instance |
| Failover | None — rebuild from scratch if server is unrecoverable |
| Monitoring | Uptime Kuma alerts on server unreachable (P1-14) |

**Rationale:** Office servers are replaceable. The team can rebuild a dev environment in hours from Docker Compose files and the latest backup. 24-hour RPO means worst case we lose one day of development data — this is acceptable because all code is in Git and test data can be regenerated.

### Tier 2 — VPS Production (Hetzner / DigitalOcean — Early Customers)

Customer-facing. Data loss affects real users. But this tier serves early customers (first 1–5 tenants) and the infrastructure budget is constrained.

| Parameter | Target |
| --- | --- |
| RTO | 4 hours |
| RPO | 1 hour |
| Backup frequency | Continuous WAL archiving to S3 (PostgreSQL) + hourly pg_basebackup snapshots |
| Backup destination | S3 bucket in a different region (encrypted, per ADR-006) |
| Redis backup | RDB snapshot every 6 hours to S3 |
| Restoration procedure | Point-in-time recovery using WAL archive + latest base backup |
| Failover | Manual — provision new VPS, restore from backup, update DNS |
| Monitoring | Uptime Kuma + Grafana alerts (P1-14) |
| Tested restoration | Monthly — restore from backup to a test VPS, verify data integrity, document results |

**Rationale:** 4-hour RTO is achievable with manual failover — provision a new VPS (~5 minutes on Hetzner), restore PostgreSQL from WAL archive (~30 minutes for small database), configure NGINX and DNS (~30 minutes), verify and smoke test (~1 hour), buffer (~2 hours). 1-hour RPO via continuous WAL archiving means worst case we lose 1 hour of ticket data.

**Monthly restoration drill:** FTR does not accept "we have backups" — it requires tested restoration procedures with documented results. The monthly drill is scheduled as a calendar event with results recorded in `/docs/operations/dr-drill-log.md`.

### Tier 3 — AWS Production (Scaled Deployment)

Customer-facing at scale. Multiple tenants. Revenue-generating. Higher availability expectations.

| Parameter | Target |
| --- | --- |
| RTO | 1 hour |
| RPO | 5 minutes |
| Backup frequency | RDS automated backups with continuous transaction log backup (5-minute granularity). Daily automated snapshots retained 30 days. |
| Backup destination | RDS cross-region backup (automated by AWS) |
| Redis backup | ElastiCache automatic snapshots daily + Redis replication for failover |
| Restoration procedure | RDS point-in-time recovery (automated, 5-minute granularity) OR restore from snapshot |
| Failover | Multi-AZ RDS — automatic failover on primary failure. ECS/K3s: rolling deployment with health checks, automatic container restart. |
| DNS failover | Route 53 health checks with failover routing (if multi-region, future consideration) |
| Monitoring | CloudWatch alarms + Grafana dashboards + PagerDuty/Opsgenie alerting (P1-14) |
| Tested restoration | Monthly — restore RDS snapshot to test instance, verify data integrity, document results |

**Rationale:** AWS infrastructure provides the building blocks for 1-hour RTO and 5-minute RPO without custom engineering. Multi-AZ RDS handles database failover automatically. The application layer (ECS/K3s) is stateless — containers restart automatically on failure. The 1-hour RTO includes time for detection, automated failover, DNS propagation, and verification.

---

## What Gets Backed Up

| Component | Contains | Backup Method | Tier 1 | Tier 2 | Tier 3 |
| --- | --- | --- | --- | --- | --- |
| PostgreSQL | All application data, tenant data, audit logs | pg_dump / pg_basebackup / RDS snapshots | Daily | Continuous WAL | RDS automated (5-min) |
| Redis | Session cache, BullMQ job state, SLA timer cache | RDB snapshots | Not backed up (rebuildable) | Every 6 hours | ElastiCache daily |
| Application code | Codebase, Dockerfiles, configs | Git (GitHub) | Continuous (Git push) | Continuous | Continuous |
| Terraform state | AWS infrastructure definitions | S3 backend with versioning (ADR-008) | N/A | N/A | Versioned S3 |
| Secrets | API keys, DB passwords, SMTP creds | BTP Credential Store (P1) / encrypted `.env.vault` (P2) | Manual backup | Encrypted backup in S3 | KMS-encrypted in Secrets Manager |
| Keycloak (Path 2) | User identities, realm configuration | Keycloak export (`kc.sh export`) | Weekly | Daily | Daily |
| Docker images | Application container images | Container registry (GitHub Container Registry) | On every merge | On every merge | On every merge |

---

## What Does NOT Get Backed Up (Rebuildable)

- **Redis cache data** (Tier 1 only) — cache is rebuilt on application startup from PostgreSQL
- **BullMQ job queue** — in-flight jobs are retried on restart; completed jobs are logged in PostgreSQL
- **Embedding vectors** — regenerated from source text via the embedding pipeline (P1-16)
- **Compiled frontend assets** — rebuilt from source code in CI/CD pipeline

---

## Recovery Procedures (Summary)

Detailed step-by-step procedures are documented in operational runbooks (P2-10). This section provides the decision-level overview.

### Scenario 1: Database Corruption or Loss

1. Stop application (prevent further writes)
2. Identify latest clean backup (WAL archive for Tier 2, RDS point-in-time for Tier 3)
3. Restore to a new database instance (do not attempt in-place repair)
4. Verify data integrity: row counts, latest ticket timestamps, tenant count match
5. Update application connection string to new instance
6. Restart application and verify health checks pass
7. Communicate to affected tenants with timeline and data loss assessment

### Scenario 2: Complete Server Loss (Tier 2 — VPS)

1. Provision new VPS from Terraform/Docker Compose definitions
2. Install base dependencies (Docker, NGINX, Certbot)
3. Restore PostgreSQL from S3 backup (WAL archive + base backup)
4. Restore Keycloak realm from latest export
5. Deploy application containers from registry
6. Configure NGINX and restore TLS certificates (or re-issue via Certbot)
7. Update DNS to new server IP
8. Verify end-to-end: login → create ticket → verify data

### Scenario 3: AWS Region Failure (Tier 3)

1. Multi-AZ RDS fails over automatically (no action for database)
2. ECS/K3s health checks restart failed containers automatically
3. If entire region is lost: restore from cross-region RDS backup, deploy infrastructure to secondary region via Terraform
4. Update Route 53 DNS to secondary region
5. Verify end-to-end health

---

## Constraints and Known Limitations

**Tier 2 failover is manual.**
There is no automated failover for VPS deployments. The 4-hour RTO includes human response time. Outside business hours, response may be slower. Mitigation: PagerDuty/Opsgenie alerting with escalation.

**Monthly restoration drills require dedicated time.**
Each drill takes approximately 2–4 hours including documentation. This is a recurring operational cost. The value is proven recoverability — which FTR explicitly validates.

**Cross-region backup for Tier 3 incurs AWS cost.**
RDS cross-region automated backups and S3 cross-region replication add approximately $10–30/month depending on data volume. This is a cost of doing business for FTR compliance.

**Redis data loss on Tier 1 is accepted.**
Development Redis has no backup. If the office server Redis crashes, the cache is rebuilt automatically. BullMQ jobs in flight may be lost — but these are development test jobs, not production data.

---

## Consequences

**Positive:**

- RTO and RPO defined per deployment tier — appropriate investment for each context
- FTR Reliability pillar satisfied with documented backup, tested restoration, and defined DR plan
- ARC Software Lifecycle Management has operational resilience evidence
- Monthly restoration drills prevent "backup exists but we've never tested restore" failure mode
- Recovery procedures documented at decision level here, operationalised in runbooks (P2-10)

**Negative / Trade-offs:**

- Monthly drill is a recurring time investment (~4 hours/month)
- Cross-region backup adds AWS cost
- VPS failover is manual — 4-hour RTO depends on human availability
- Three tiers to maintain and document (but each is appropriate for its context)

---

## Next Steps

- P1-18 (Backup, Restore & DR Plan) implements the backup mechanisms and writes the DR plan document
- P0-05 (Terraform) configures RDS automated backups and Multi-AZ in the AWS modules
- P2-10 (Operational Runbooks) documents step-by-step recovery procedures for each scenario
- Monthly DR drill scheduled from first production deployment onward
