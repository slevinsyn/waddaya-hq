# ADR-001 — Identity Normalisation Layer
**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-06
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions

---

## Context — How We Got Here

This decision did not begin as an architecture discussion. It began as a product strategy conversation.

### The Product Has Two Target Customer Segments

During pre-build planning, it became clear that the target market — SAP-running organisations in India and Kenya — splits into two distinct customer profiles:

**Path 1 — SAP-Native Customers** Organisations that already operate within the SAP ecosystem. They have SAP PartnerEdge access, use SAP Identity Authentication Service (IAS), and their users work inside SAP Fiori Launchpad daily. For these customers, full SAP BTP native tooling — IAS, XSUAA, Destination Service, Audit Log — is the correct and expected integration approach. This path is also required to pass the SAP App Center ARC (App Review Checklist) for marketplace listing.

**Path 2 — Affordability-Driven Customers** Organisations that run SAP but cannot or will not adopt full SAP BTP native tooling due to cost, team capability, or licensing constraints. For these customers, open-source identity management — specifically Keycloak — is the practical and affordable alternative. Forcing them onto IAS would make the product inaccessible to this segment entirely.

The business decision was therefore: **support both identity paths to serve both segments.**

---

## The Problem This Decision Created

Once the two-path model was confirmed, a critical architectural problem emerged immediately.

The ITSM backend is built on **SAP CAP (Node.js)** using declarative `@restrict` annotations for row-level authorisation. CAP's authorisation model is tightly coupled to **XSUAA JWT tokens** via the `@sap/xssec` middleware. CAP reads user roles, tenant context, and attribute claims directly from the XSUAA token structure.

**Keycloak issues fundamentally different JWT tokens.** The claims structure, signing mechanism, role format, and tenant context fields are all different from what XSUAA produces.

This created a hard conflict:

|  | XSUAA Token | Keycloak Token |
| --- | --- | --- |
| Role claims | `scope` array with XSUAA format | `realm_roles` or custom claims |
| Tenant context | `zid` (zone ID) | Custom claim — not standardised |
| Validated by | `@sap/xssec` middleware | Keycloak adapter or custom middleware |
| CAP `@restrict` works natively | ✅ Yes | ❌ No |
| Fiori Launchpad compatible | ✅ Yes | ❌ No |

If both token types were passed directly into the CAP backend without any normalisation:

1. Path 2 users would fail authorisation on every CAP service call
2. Custom auth middleware would need to be written and maintained **alongside** XSUAA middleware — two auth systems inside the same codebase
3. Every `@restrict` annotation would need duplicate logic for both token formats
4. The two paths would drift apart over time as the product evolved — creating an invisible maintenance debt that compounds with every feature added

### Three Options Were Evaluated

**Option B — True Parallel Backends**
Run two separate CAP service instances. Path 1 is fully XSUAA-native. Path 2 is Keycloak-native with its own middleware stack.

*Why rejected:* This means maintaining two versions of every service, every bug fix, and every new feature in parallel. By Phase 3 (multi-tenancy, ESM modules, analytics) this doubles the engineering cost of every delivery. It also makes cross-path feature parity impossible to guarantee without significant overhead. Rejected on velocity and maintainability grounds.

**Option C — Keycloak Only, Federated Into IAS**
Use Keycloak as the universal identity provider and federate it into IAS so all tokens ultimately come from IAS/XSUAA regardless of customer type.

*Why rejected:* This negates the cost advantage for Path 2 customers entirely. If Keycloak must connect to IAS, the customer still needs an IAS tenant — which defeats the purpose of the affordability path. Also introduces federation complexity that adds failure points to the auth flow. Rejected on product-market fit grounds.

**Option A — Identity Normalisation Layer (Selected)**
Introduce a thin, purpose-built layer that sits between the identity providers and the CAP backend. Both IAS/XSUAA tokens and Keycloak tokens enter this layer. They are validated against their respective providers, claims are extracted and mapped, and a single normalised internal token is issued. The CAP backend always receives this normalised token — it never knows or cares which IdP the user authenticated against.

*Why selected:* The CAP backend stays clean and IdP-agnostic. `@restrict` annotations work identically for both paths. The role model lives in one place. Feature development happens once and applies to all customers. The normalisation layer itself is a well-defined, testable seam that can evolve independently of business logic.

---

## Decision

**We will implement an Identity Normalisation Layer (INL) as the single authorisation gateway between all identity providers and the CAP backend.**

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     USER (Browser / Fiori)                  │
└──────────────────────┬──────────────────────────────────────┘
                       │
          ┌────────────┴────────────┐
          │                         │
   ┌──────▼──────┐           ┌──────▼──────┐
   │  SAP IAS    │           │  Keycloak   │
   │  (Path 1)   │           │  (Path 2)   │
   └──────┬──────┘           └──────┬──────┘
          │  SAML 2.0 / OAuth 2.0   │  OAuth 2.0 / OIDC
          │                         │
   ┌──────▼─────────────────────────▼──────┐
   │                                        │
   │     Identity Normalisation Layer       │
   │                                        │
   │  1. Validate token against issuer      │
   │  2. Extract claims (roles, tenant,     │
   │     user identity)                     │
   │  3. Map to internal claims schema      │
   │  4. Issue normalised internal token    │
   │                                        │
   └──────────────────┬─────────────────────┘
                      │  Normalised Internal Token
                      │  (consistent claims structure)
   ┌──────────────────▼─────────────────────┐
   │                                        │
   │         SAP CAP Backend                │
   │                                        │
   │  @restrict annotations work            │
   │  identically for all users             │
   │  regardless of IdP origin              │
   │                                        │
   └────────────────────────────────────────┘
```

### Normalised Internal Claims Schema

Every token exiting the INL will carry the following claims regardless of origin IdP:

| Claim | Description | Example |
| --- | --- | --- |
| `sub` | Unique user identifier | `user-uuid-123` |
| `tenant_id` | Customer tenant identifier | `waddaya-tenant-ke-001` |
| `email` | User email address | `john@customer.co.ke` |
| `roles` | Array of normalised ITSM roles | `\\["Agent", "TeamLead"\\]` |
| `idp_source` | Origin identity provider | `IAS` or `KEYCLOAK` |
| `display_name` | Full name for UI display | `John Mwangi` |
| `iat` | Issued at timestamp | Unix timestamp |
| `exp` | Expiry timestamp | Unix timestamp |

The `idp_source` claim is retained for audit logging purposes only. No business logic in the CAP backend should ever branch on this value.

---

## Role Mapping

ITSM roles are defined canonically in `xs-security.json`. The INL is responsible for mapping IdP-specific role representations to these canonical roles.

| Canonical ITSM Role | XSUAA Scope (Path 1) | Keycloak Realm Role (Path 2) |
| --- | --- | --- |
| `WaddayaPlatformAdmin` | `itsm.platform.admin` | `waddaya_platform_admin` |
| `TenantAdmin` | `itsm.tenant.admin` | `tenant_admin` |
| `Admin` | `itsm.admin` | `admin` |
| `TeamLead` | `itsm.teamlead` | `team_lead` |
| `Agent` | `itsm.agent` | `agent` |
| `EndUser` | `itsm.enduser` | `end_user` |

Role mapping configuration is externalised — not hardcoded in the INL. It is stored per-tenant in the database and loaded at startup. This allows a customer's Keycloak roles to have non-standard names without requiring a code change.

---

## Actor Registry

The following actors exist in the auth flow. All are created and managed via the onboarding CLI (P2-06) — no manual user provisioning by the Waddaya team after initial setup.

| Actor | Description | Created By |
| --- | --- | --- |
| **Waddaya Platform Admin** | Internal Waddaya operator. Provisions tenants, manages platform config, accesses super-admin console. | Waddaya team at product setup |
| **Tenant Admin** | Customer's own administrator. Manages their users, roles, and ITSM configuration within their tenant. | Onboarding CLI (P2-06) |
| **Admin** | Senior ITSM user within a tenant. Manages service catalog, SLA policies, resolver groups. | Tenant Admin |
| **Team Lead** | Manages a resolver group. Assigns tickets, monitors SLA, escalates. | Tenant Admin |
| **Agent** | Handles and resolves tickets within their assigned team. | Tenant Admin |
| **End User** | Raises incidents and service requests. Has no visibility into other users' tickets. | Tenant Admin or self-registration (configurable) |

---

## Constraints and Known Limitations

**Fiori Launchpad integration is Path 1 only.**
SAP Fiori Launchpad requires XSUAA and IAS. Path 2 customers using Keycloak will access the ITSM portal via direct URL only. They cannot launch the application as a Fiori tile. This is a known and accepted constraint. It must be clearly communicated during sales and onboarding for Path 2 customers.

**SAP ARC submission covers Path 1 only.**
The ARC package submitted to SAP for marketplace listing describes the Path 1 architecture exclusively. Path 2 (Keycloak) is an out-of-box deployment option and is not subject to ARC review.

**BTP native services assume XSUAA context.**
SAP Audit Log Service, Credential Store, and Destination Service all operate within a XSUAA/BTP context. For Path 2 customers, equivalent open-source or self-hosted alternatives must be used or these services must be proxied via a BTP service account. This is to be addressed in the Path 2 infrastructure design (separate decision record).

---

## Consequences

**Positive:**

* CAP backend is IdP-agnostic — `@restrict` annotations work identically for all customers
* Role model lives in one place — `xs-security.json` remains the single source of truth
* Every new feature built once applies to both customer paths automatically
* INL is a clean, independently testable seam
* Vendor lock-in risk reduced — future IdP additions require only a new INL adapter

**Negative / Trade-offs:**

* INL adds one additional component to build and maintain in Phase 1
* Token round-trip adds marginal latency (expected \<20ms, acceptable)
* Role mapping configuration adds onboarding complexity — must be covered by CLI (P2-06)

---

## Next Steps

This ADR feeds directly into the following upcoming work:

1. **Process Map — Auth Flow** (both paths, full swim lane diagram)
2. **Use Cases** — Login, Role Assignment, Session Expiry, Token Refresh
3. **INL Technical Design** — token validation, claims extraction, mapping config schema
4. **xs-security.json** update to include `WaddayaPlatformAdmin` and `TenantAdmin` roles
5. **P2-06 CLI update** — onboarding must configure role mapping for both IdP types
6. **ADR-002** — Path 2 infrastructure design (Keycloak deployment, BTP service alternatives)

---

*This document is part of the Waddaya Solutions ITSM architecture decision record series stored in `/docs/adr/`.*