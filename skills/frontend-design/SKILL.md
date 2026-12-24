---
name: frontend-design
description: "UI rules and the visual-review handoff for repos set up with SDD (a sdd.md exists). Use for any work a user can see - components, layout, styling, UX flows, typography, dashboards, tables, forms, modals, navigation."
---

# Frontend Design

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo doesn't use the SDD workflow. Skip this skill and carry on with the task.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## When to Load

Load this file and apply these rules any time work touches the UI — new components, layout changes, styling, UX flows, spacing, typography, dashboards, tables, forms, modals, navigation. If it's visible to a user, these rules apply.

---

## Use a Design Skill If One Is Installed

If a dedicated frontend-design skill from another plugin is available in this session (for example `frontend-design:frontend-design`), invoke it before writing any significant UI code and let it inform the implementation. If there isn't one, the standard below is enough.

---

## Design Standard

The output must look like a human made deliberate design decisions — not like a default AI-generated interface. Specifically:

- No generic card grids with rounded corners and drop shadows on everything
- No placeholder grey boxes or skeleton layouts that stay in production
- No "clean and minimal" as a substitute for actual visual hierarchy
- No default Tailwind component dumps (don't just stack `p-4 rounded-lg bg-white shadow`)
- Spacing, typography weight, and colour use should feel intentional, not default

The UI should match the project's own theme and design system (see below). Whatever the aesthetic, it should feel precise and purposeful, consistent with the product's established visual identity.

---

## Design System Constraints

Follow **Design system** in `sdd.md`: tokens, palette, utility classes, component library. If it says there is no design system, ask the dev before introducing new colours or styles.

---

## Post-Implementation Validation

By default, you don't drive a browser. Automated visual validation costs far more context than it returns, and a screenshot is a poor substitute for the dev looking at the screen they already have open. What you owe them instead is a self-review against the rules below, plus a short, specific list of what to look at. If the dev explicitly okays Playwright, you may check that list yourself, following **Browser validation (dev opt-in)** in `sdd:spec-implementation` (Step 7). Screenshots are fair game here, since the criteria are visual. The self-review still comes first.

### Self-review before handing over

Read your own diff against the design system rules and fix what you find:

- Project theme applied consistently — no off-theme backgrounds, no hardcoded colours
- CSS tokens / design-system values used, not raw hex values
- No generic card grids with rounded corners and drop shadows on everything
- Spacing, typography weight, and colour use are intentional and consistent with neighbouring components
- Responsive classes are actually present on anything that needs to reflow — a grid with no breakpoint variants is a bug you can see in the code

Typecheck, lint, and build must pass before you hand anything over — the commands are in `CLAUDE.md` → **Verification Commands**.

### The handoff

Tell the dev what changed, where to look, and what you're unsure about:

> **`<role-a-route>/invoices` — new filter bar above the table.**
>
> - Sign in as: `<role-a>`
> - Worth a look at 375px too — the filter row wraps to two lines below `sm` and I'd like a second opinion on whether that reads as intentional.
> - I used the existing `--surface-2` token for the bar background to match the toolbar on the settings page.

Rules for the handoff:

- **Name the route and the auth role.** Those are the two things that cost the dev time to work out.
- **Call out breakpoints you changed behaviour at**, so they know where to resize. Mobile / tablet / desktop (375 / 768 / 1440 unless `sdd.md` lists others) is the usual set — but only flag the ones your change actually affects.
- **Flag judgement calls explicitly.** Anything where you weren't confident — hierarchy, spacing, weight, a token choice — say so plainly rather than presenting it as finished:

  > "This is functional but I'm not confident the spacing between the filter bar and the table is right. Can you look before I move on?"

- **Don't hand over a list of everything you touched.** Point at what needs a human eye.

### When the dev reports something broken

Fix it and hand back just the affected surface — not the whole list again. If the same issue survives **3 fix-and-hand-back rounds**, stop and ask for what you can't see from the code: the rendered DOM for that element, the computed styles, or a screenshot from them. Guessing a fourth time is worse than asking.
