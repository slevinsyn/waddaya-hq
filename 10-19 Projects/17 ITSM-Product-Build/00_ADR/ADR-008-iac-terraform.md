# ADR-008 — Infrastructure as Code Tooling Choice (Terraform)

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-002 (Path 2 Infrastructure), P0-05 (Terraform task), ADR-006 (Encryption), ADR-007 (DR)

---

## Context — Why IaC Is a Certification Requirement

AWS FTR's Operational Excellence pillar explicitly requires Infrastructure as Code. The FTR checklist evaluates whether production infrastructure is defined in code, version-controlled, and reproducible. Manual console provisioning — even if well-documented — is an FTR failure point.

Beyond certification, IaC solves a practical problem: Wone-ITSM has multiple deployment contexts (office servers, VPS, AWS production) and will onboard multiple customers, each potentially needing their own infrastructure instance. Without IaC, every new customer deployment is a manual process — error-prone, undocumented, and unrepeatable.

The IaC tool must support:

1. **AWS resources** — VPC, RDS, ElastiCache, ECS/EKS, ALB, S3, IAM, KMS, CloudTrail, Security Hub
2. **State management** — track what infrastructure exists, detect drift, prevent conflicts
3. **Modularity** — reusable modules for per-customer infrastructure provisioning
4. **CI/CD integration** — `plan` and `apply` from GitHub Actions, not from a developer's laptop
5. **Team learnability** — the DevOps work is handled by Sarthak and associate developers, not a dedicated platform team

---

## Options Evaluated

### Option A — AWS CloudFormation

AWS-native IaC. YAML/JSON templates, deep AWS integration, no state file management.

**Why rejected:**

- **AWS-only.** CloudFormation manages AWS resources exclusively. Wone-ITSM also has VPS deployments (Hetzner, DigitalOcean) and potentially other cloud providers in future. CloudFormation cannot manage non-AWS infrastructure.
- **Verbose syntax.** CloudFormation YAML templates are significantly more verbose than equivalent Terraform HCL. A simple VPC + RDS + ALB setup that takes 150 lines in Terraform takes 400+ lines in CloudFormation.
- **Slower iteration.** CloudFormation stack updates are slower than Terraform applies. Rollback behaviour is sometimes unpredictable (stack stuck in `ROLLBACK_IN_PROGRESS`).
- **Limited community modules.** Terraform's module registry has significantly more community-maintained modules than CloudFormation's equivalent.

### Option B — AWS CDK (Cloud Development Kit)

Infrastructure defined in TypeScript/Python, compiled to CloudFormation under the hood.

**Why rejected:**

- **Still AWS-only** — CDK generates CloudFormation, inheriting all its limitations.
- **Abstraction leakage.** When CDK-generated CloudFormation fails, debugging requires understanding both CDK's abstraction layer and the underlying CloudFormation. For an associate-level team, this double abstraction adds debugging complexity.
- **Dependency on CDK version compatibility.** CDK constructs have version pinning requirements that can conflict with application dependencies (both are Node.js/TypeScript).
- **Overkill for this scope.** CDK's strength is complex infrastructure with loops, conditionals, and programmatic generation. Wone-ITSM's AWS infrastructure is straightforward (VPC, RDS, Redis, ECS, ALB) — it does not need programmatic infrastructure generation.

### Option C — Pulumi

Infrastructure as code using real programming languages (TypeScript, Python, Go).

**Why rejected:**

- **Smaller ecosystem.** Pulumi's provider coverage and community module library is smaller than Terraform's.
- **State management complexity.** Pulumi requires either Pulumi Cloud (paid service) or self-managed state backend. Terraform's S3 + DynamoDB state backend is simpler and free.
- **Team learning curve.** While Pulumi uses familiar languages, the infrastructure-as-code patterns (resource lifecycle, dependencies, drift detection) are Pulumi-specific. Terraform's HCL is more widely documented with more learning resources.

### Option D — Terraform (Selected)

HashiCorp Terraform with HCL (HashiCorp Configuration Language). Open-source (BSL license since 2023, but core functionality remains free). Multi-cloud. Massive ecosystem.

**Why selected:**

- **Multi-cloud.** Terraform manages AWS, Hetzner, DigitalOcean, and any future cloud provider from the same tool and workflow. One IaC tool for all deployment paths.
- **State management is solved.** S3 backend with DynamoDB locking is the standard pattern — free, reliable, well-documented. State is versioned via S3 versioning for rollback.
- **Largest module ecosystem.** The Terraform Registry has production-grade modules for every AWS service Wone-ITSM uses. No need to write VPC, RDS, or ALB configurations from scratch.
- **AI tooling support.** Terraform HCL has strong support in GitHub Copilot and Claude — the associate developers can get AI assistance when writing infrastructure code.
- **CI/CD integration.** `terraform plan` in PR checks, `terraform apply` on merge — straightforward GitHub Actions integration. Plan output is human-readable and reviewable in PR comments.
- **Team learnability.** HCL is declarative and purpose-built for infrastructure. It is simpler than a general-purpose programming language for this use case. Extensive documentation, tutorials, and community resources exist.

---

## Decision

Terraform is the IaC tool for all Wone-ITSM infrastructure provisioning. All production infrastructure must be defined in Terraform. Manual console provisioning is prohibited for production environments.

---

## Architecture

### Repository Structure

```
/infra/
├── modules/
│   ├── vpc/                 # VPC, subnets, NAT gateway, security groups
│   ├── rds-postgres/        # RDS PostgreSQL with encryption, backups, Multi-AZ
│   ├── elasticache-redis/   # ElastiCache Redis with encryption
│   ├── ecs-cluster/         # ECS Fargate or K3s cluster definition
│   ├── alb/                 # Application Load Balancer with TLS
│   ├── s3-buckets/          # S3 buckets with SSE-KMS encryption
│   ├── iam/                 # IAM roles, policies (least privilege)
│   ├── security-baseline/   # CloudTrail, Security Hub, GuardDuty, Config
│   └── monitoring/          # CloudWatch alarms, dashboards
├── environments/
│   ├── production/
│   │   ├── main.tf          # Composes modules for production
│   │   ├── variables.tf     # Production-specific variables
│   │   ├── terraform.tfvars # Production values (not in Git — fetched from Secrets Manager)
│   │   └── outputs.tf       # Connection strings, endpoints
│   └── staging/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── backend.tf               # S3 + DynamoDB state configuration
└── versions.tf              # Provider version constraints
```

### State Management

| Aspect | Configuration |
| --- | --- |
| Backend | S3 bucket (encrypted, versioned) |
| Locking | DynamoDB table |
| State per environment | Separate state files: `production/terraform.tfstate`, `staging/terraform.tfstate` |
| Access | IAM role restricted to CI/CD pipeline and Sarthak (break-glass) |

### CI/CD Integration

| Trigger | Action |
| --- | --- |
| PR to `/infra/` | `terraform init` → `terraform plan` → output posted as PR comment |
| Merge to main (infra changes) | `terraform plan` → manual approval gate → `terraform apply` |
| Scheduled (weekly) | `terraform plan` with no apply — drift detection. Alert if plan shows changes not initiated by the team. |

---

## Rules

1. **No manual console provisioning for production.** Every AWS resource in production must exist in Terraform. If a resource is created manually (emergency fix), it must be imported into Terraform state within 24 hours.

2. **Every module enforces encryption by default.** The RDS module must require `storage_encrypted = true`. The S3 module must require `server_side_encryption_configuration`. No module should allow unencrypted resource creation — this is the IaC-level enforcement of ADR-006.

3. **All resources tagged.** Every resource must carry tags: `Environment`, `Project` (wone-itsm), `Owner` (waddaya), `ManagedBy` (terraform). Tags enable cost tracking and resource identification.

4. **Provider versions pinned.** `versions.tf` pins the AWS provider to a specific minor version. Upgrades are deliberate and tested in staging before production.

5. **Sensitive values never in Git.** `terraform.tfvars` for production is not committed to Git. Sensitive values (DB passwords, API keys) are fetched from AWS Secrets Manager via Terraform data sources at apply time.

6. **Office servers are NOT managed by Terraform.** DEV and STAGING on office servers are provisioned via Docker Compose (P0-02). Terraform is for the AWS production path only. This avoids forcing IaC complexity onto development environments where Docker Compose is sufficient and faster.

---

## Scope Boundaries

| Managed by Terraform | NOT Managed by Terraform |
| --- | --- |
| AWS VPC, subnets, routing | Office server setup (Docker Compose) |
| RDS PostgreSQL | Application code deployment (handled by CI/CD pipeline) |
| ElastiCache Redis | Keycloak realm configuration (handled by Keycloak admin CLI) |
| ECS/K3s cluster infrastructure | SAP BTP service bindings (handled by BTP CLI/cockpit) |
| ALB, target groups, listeners | DNS records (managed in domain registrar unless Route 53) |
| S3 buckets | GitHub repository settings |
| IAM roles and policies | Application secrets values (Terraform creates Secrets Manager secret; application manages the value) |
| KMS keys | |
| CloudTrail, Security Hub, GuardDuty | |
| CloudWatch alarms and dashboards | |

---

## Constraints and Known Limitations

**Terraform BSL license (2023).**
HashiCorp changed Terraform's license from MPL to BSL in August 2023. The BSL allows free use for non-competing products. Wone-ITSM is an ITSM product, not an infrastructure management product — BSL does not apply as a restriction. If license concerns emerge, OpenTofu (the open-source Terraform fork) is a drop-in replacement with identical HCL syntax.

**State file is a single point of failure.**
If the S3 state backend is lost, Terraform loses track of all managed resources. Mitigation: S3 versioning is enabled on the state bucket, cross-region replication is configured, and the state bucket has its own backup policy.

**Learning curve for associate developers.**
HCL is not a general-purpose language — it requires learning Terraform-specific concepts (state, plan/apply lifecycle, resource dependencies, data sources). Mitigation: Sarthak writes the initial modules; developers modify variables and environment configs. AI tooling (Copilot, Claude) assists with HCL syntax.

---

## Consequences

**Positive:**

- FTR Operational Excellence requirement for IaC is satisfied
- Production infrastructure is reproducible — new customer deployments are repeatable
- Drift detection (weekly plan) catches manual changes before they become invisible
- Encryption and tagging enforced at the module level — cannot be accidentally skipped
- Multi-cloud capable — same tool for AWS, Hetzner, DigitalOcean if needed
- CI/CD integration provides infrastructure change review (plan in PR) before apply

**Negative / Trade-offs:**

- Learning curve for the team (mitigated by Sarthak writing initial modules + AI assistance)
- State file management requires care (mitigated by S3 versioning + cross-region replication)
- BSL license introduces theoretical future risk (mitigated by OpenTofu as escape hatch)
- Not applicable to office servers — two infrastructure management approaches coexist (Terraform for AWS, Docker Compose for office)

---

## Next Steps

- P0-04 (FTR Security Baseline) — Terraform's `security-baseline` module implements CloudTrail, Security Hub, GuardDuty
- P0-05 (IaC Task) — initialise Terraform project, create all modules, configure S3 backend
- P1-18 (Backup/DR) — RDS backup configuration is defined in the `rds-postgres` module
- CI/CD pipeline (GitHub Actions) — add `terraform plan` on PR and `terraform apply` on merge for `/infra/` changes
