# ADR-004 — React with UI5 Shell Wrapper (Frontend Strategy)

**Project:** ITSM BTP Marketplace (Waddaya Solutions)
**Date:** 2026-03-18
**Status:** Accepted
**Authored by:** Architecture & Product — Waddaya Solutions
**Supersedes:** None
**Related:** ADR-001 (INL — Path 1/Path 2 model), ADR-002 (Path 2 Infrastructure)

---

## Context — The Frontend Has Two Masters

Wone-ITSM's frontend must satisfy two competing requirements:

1. **SAP ARC compliance (Path 1):** The application must embed in SAP Fiori Launchpad as a tile, present a recognisable SAP UI5 ShellBar (user avatar, notifications, product switcher), and use SAP design tokens for visual consistency with the Fiori ecosystem. ARC reviewers evaluate UX compliance.

2. **Developer velocity and team capability (both paths):** The development team is associate-level, experienced with React, and supported by AI-assisted development tooling. The UI/UX designer produces Figma files with a React component library in mind. The product roadmap includes complex interactive features (analytics dashboards with Recharts, drag-and-drop workflow builders, real-time ticket updates) that are significantly easier to build in React than in SAPUI5.

These two requirements pull in opposite directions. Full SAPUI5 would satisfy ARC but cripple delivery speed. Full React would enable velocity but fail ARC.

---

## Options Evaluated

### Option A — Full SAPUI5 / Fiori Elements

Build the entire frontend using SAPUI5 framework and Fiori Elements templates.

**Why rejected:**

- **Team skill mismatch.** Associate-level developers have React experience, not SAPUI5. SAPUI5 has a steep learning curve, limited community resources compared to React, and AI coding tools (Copilot, Claude) have weaker SAPUI5 training data.
- **Velocity impact.** SAPUI5's XML view model and MVC pattern are significantly slower for iterative UI development than React's component model. Features that take 2 days in React take 5–7 days in SAPUI5 for this team.
- **Fiori Elements limitations.** Fiori Elements generates standard list/detail views well but cannot support custom dashboards (P3-03), drag-and-drop workflow builders, or the real-time ticket update UX planned for the product.
- **Path 2 incompatibility.** SAPUI5 assumes a Fiori Launchpad context. Path 2 customers access via direct URL — SAPUI5 without Fiori Launchpad produces an awkward shell-less experience.

### Option B — React with UI5 Web Components Shell (Selected)

Build the entire internal UI in React. Wrap the React application with `@ui5/webcomponents-react` for the ShellBar component only. Path 1 customers see the Fiori ShellBar and can launch the app as a Fiori tile. Path 2 customers access the same React app via direct URL with a simplified header (no Fiori-specific shell).

**Why selected:**

- **Best of both worlds.** ARC compliance is achieved via the UI5 ShellBar wrapper. Development velocity is maintained via React internals.
- **Team-appropriate.** React is the team's strength. AI-assisted development works well with React. The UI/UX designer's Figma workflow maps directly to React components.
- **Path 2 natural.** Without the Fiori shell, the React app works as a standard SPA via direct URL — no awkward framework workaround needed.
- **SAP's own recommendation.** SAP's documentation for UI5 Web Components explicitly supports this hybrid pattern — "use web components in any web framework." This is not a hack; it is a supported integration path.

### Option C — Next.js (Full React Framework)

Use Next.js for SSR, routing, and the full React framework experience.

**Why rejected:**

- **Overhead for this use case.** Wone-ITSM is a SPA — it does not need server-side rendering. Next.js adds build complexity, server infrastructure, and framework opinions (file-based routing, API routes) that conflict with the CAP backend's OData/REST endpoints.
- **ARC complexity.** Integrating Next.js output into Fiori Launchpad tile hosting is non-trivial and not documented by SAP.
- **Unnecessary for team size.** Next.js benefits emerge at scale (SEO, ISR, edge caching). A 2-developer team building an internal enterprise tool does not need these capabilities.

---

## Decision

The Wone-ITSM frontend is built in **React** with `@ui5/webcomponents-react` used exclusively for the Fiori ShellBar wrapper (Path 1). All internal components, pages, and interactions are standard React.

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  Path 1 — Fiori Launchpad Tile                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  @ui5/webcomponents-react ShellBar                    │  │
│  │  (user avatar, notifications, product switcher)       │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │                                                 │  │  │
│  │  │           React Application                     │  │  │
│  │  │           (React Router, components,            │  │  │
│  │  │            state management, Recharts,          │  │  │
│  │  │            all business UI)                     │  │  │
│  │  │                                                 │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│  Path 2 — Direct URL Access                                │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  Simplified Header (React component, no UI5)          │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │                                                 │  │  │
│  │  │           React Application                     │  │  │
│  │  │           (identical codebase)                  │  │  │
│  │  │                                                 │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

The React application is identical in both paths. The only difference is the shell wrapper, determined at build time by an environment variable (`DEPLOYMENT_PATH=1` or `DEPLOYMENT_PATH=2`).

---

## Rules

1. **Pin `@ui5/webcomponents-react` to a specific minor version.** UI5 Web Components releases can introduce breaking changes. Pin to the version validated during P2-04 development and upgrade deliberately.

2. **Do not mix UI5 Web Components and React component libraries.** Use UI5 Web Components for the ShellBar only. All other components (buttons, forms, tables, modals, charts) are React. Do not import UI5 buttons alongside React buttons — this creates visual inconsistency and bundle bloat.

3. **SAP Design Tokens for theming only.** Apply SAP Fiori design tokens (colours, spacing, typography) to the React components for visual consistency with the Fiori ecosystem. This is CSS-level — not component-level.

4. **No Figma-to-code generation tools.** Locofy, Anima, Builder.io and similar tools are explicitly rejected. They produce a third source of truth (generated code) that conflicts with developer-owned components and the Figma design system. The workflow is: Sarthak produces wireframes → UI/UX designer refines in Figma → developers build React components from Figma. No code generation step.

5. **Component reuse is mandatory.** No duplicate React components across modules. Incident creation form, ticket detail view, and service request form share common components (field renderers, status badges, comment threads, file upload). A shared component library (`/src/components/shared/`) is enforced from Sprint 1.

---

## Constraints and Known Limitations

**Fiori Launchpad tile configuration is Path 1 only.**
Path 2 customers cannot launch the application from Fiori Launchpad. This is an accepted constraint from ADR-001. Sales and onboarding must communicate this clearly.

**UI5 ShellBar notifications require custom implementation.**
The UI5 ShellBar notifications bell is a UI element — it does not come with a notification backend. Wone-ITSM must build the notification data source (WebSocket or polling) and feed it to the ShellBar component.

**React version must be compatible with `@ui5/webcomponents-react`.**
The UI5 Web Components React wrapper has specific React version requirements. React upgrades must be validated against the pinned `@ui5/webcomponents-react` version before merging.

---

## Consequences

**Positive:**

- Developer velocity maximised — React is the team's strength and AI tooling works best with it
- ARC compliance achieved via UI5 ShellBar without sacrificing internal development speed
- Path 2 works naturally as a standard SPA — no framework workaround
- Figma → React workflow is direct and well-understood
- Component reuse enforced from the start prevents UI debt accumulation

**Negative / Trade-offs:**

- Not "pure" Fiori — ARC reviewers may ask why full SAPUI5 was not used (answer: documented in this ADR with SAP's own hybrid recommendation as justification)
- `@ui5/webcomponents-react` version pinning creates a maintenance checkpoint on every upgrade
- Two shell variants (UI5 ShellBar vs simplified header) must be tested in CI for both paths

---

## Next Steps

- P1-05 through P1-07 (ITIL modules) build React frontend components against the shared component library
- P2-04 (Fiori Shell Compliance) implements the UI5 ShellBar wrapper and validates ARC compliance
- UI/UX designer produces Figma designs using SAP design tokens for colour and typography consistency
- P4-05 (Multi-Language Support) applies i18next to the React component tree
