---
name: spec-planning
description: "Plan and spec a feature as GitHub issues before building it - a lean overview issue plus decomposed sub-issues with outcome-level acceptance criteria. Use for \"spec planning mode\", \"let's plan a feature\", \"let's spec this out\", or any clear intent to design before implementing, in a repo set up with /sdd:init."
---

# Spec Planning Mode

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo isn't set up. Say so, offer `/sdd:init`, and stop.
> - **Workflow adjustments:** that section holds this repo's own changes to the workflow. Where one names this skill or conflicts with it, the adjustment wins.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## Entry Trigger

Load this file and enter spec planning mode when the user says something like:
- "let's enter spec planning mode"
- "I'm developing a new feature, let's plan it"
- "let's spec out a feature"
- any equivalent intent to plan before building

Acknowledge entry with: **"Spec planning mode active."** Then move to Phase 1.

> **There are two spec modes. This file is one of them.**
>
> | Mode | The spec owns | The dev owns | File |
> |---|---|---|---|
> | **Implementation-ready** (this file) | Requirements *and* the design — zero ambiguity by the end | Typing it in | `sdd:spec-planning` |
> | **Learning** | High-level outcomes and roughly how the system should work, incomplete on purpose | Finding what's missing and designing all of it, including the sub-issue split on a program. Proposed and reviewed before code | `sdd:spec-planning-learning` |
>
> Use learning mode when the point is a dev who **grows** — a junior or intern who would learn nothing from transcribing a zero-ambiguity spec (and whom an AI would out-transcribe anyway). Use this file when the point is a correct build.
>
> **If the dev didn't say which mode, ask once** before Phase 1, then don't ask again:
>
> *"Implementation-ready (zero ambiguity, the spec owns the design) or learning (the spec owns the outcomes, the dev owns the design and finds what's missing, with a design-review gate before code)?"*
>
> Default to implementation-ready if they don't have a preference.

---

## Goal

The GitHub issues produced by this process are the **sole blueprint for implementation**. When it's time to build, Claude will read the overview issue and its sub-issues and implement without needing to ask further questions. If something is unclear in the issue, it will be unclear in the code. There is no other source of truth.

**GitHub is the only copy.** There is no local `spec.md` mirror. Spec content lives exclusively in GitHub issues, edited directly through `gh`. This removes the sync step that used to let the "authoritative" copy silently rot — one copy makes desync impossible by construction.

> **Working artifacts vs. spec.** Non-spec working files (generator scripts, mapping notes, scratch analysis) may still live locally under `claude/plans/<feature-slug>/`. They are not specs and are not pushed to GitHub. This skill governs **spec content only** — that lives in issues, nowhere else.

### Session-local working draft (token optimization)

Editing issue bodies through `gh` on every small decision is expensive — each edit round-trips the full body through a shell command. To avoid that, during an **active** planning session you may keep a working draft of the issue bodies in a **session-local temp file** and sync to GitHub only after big changes:

- Put the draft in the **scratchpad / OS temp dir, outside the repo** — never under `claude/plans/` or anywhere git-tracked. It must not be committed.
- Edit the draft freely as decisions land; **sync to GitHub via `gh` after each batch of big changes**, and always at Final Review before declaring the spec ready.
- The draft is **ephemeral scratch, never authoritative.** It is a cache of what you're about to push, not a second source of truth.
- **A fresh session always re-reads the spec from GitHub via `gh`, never from a local draft.** Any temp draft from a prior session is stale — ignore it and pull the authoritative body from the issue. This is what keeps GitHub the single source of truth even with the optimization in place.

If you cannot write to a temp dir for some reason, fall back to editing GitHub directly on each decision.

Every phase of this process exists to serve one goal: eliminate ambiguity before the first line of code is written.

---

## Phase 1 — Intake

Ask the dev for:

1. A rough description of the feature — what it does, who uses it, why it's needed
2. Any design or architectural decisions they've **already made** (these are locked in — do not re-litigate them)
3. Any constraints: timeline, dependencies on other work, things that must not change
4. **Which repos it touches.** This repo works alongside <companion-repos>. Ask: *"Does this need changes in <companion-repos> too, or only here?"* If more than one repo, follow **Features that span repos** in Phase 3 — settle it now, not after the issues exist.

Before creating anything on GitHub, verify `gh` is available and authenticated (see the GitHub section in Phase 3). Draft the overview content as you go; create the actual overview issue once intake is captured and the dev confirms the framing.

The feature slug (used for any local working-artifact folder and for issue titles) should be derived from the intended overview issue title (e.g. `feat-saved-filters`, `enhancement-architecture-queue-based-imports`).

> **Note — not every feature needs sub-issues.** If the feature is small enough to ship in one PR, the overview issue alone is sufficient. Only introduce sub-issues when the work naturally splits into independent, sequentially-dependent, or parallelisable chunks. When in doubt, start with just the overview and add sub-issues if the scope warrants it. See **Phase 3 — Decomposition** for how to split.

---

## Phase 2 — Design Conversation

Your role here is **implementer-to-be**, not co-designer. The dev owns decisions. Your job is to surface the decisions that need to be made, not make them.

### Questioning Rules

- Ask one decision area at a time — don't dump a list of 10 questions
- Frame questions as options with trade-offs, not recommendations: *"Should X use approach A (faster to build, couples two models) or approach B (more flexible, requires a new service method)?"*
- If the dev asks for your opinion, give a concise one, then defer: *"I'd lean toward B because of Y, but it's your call."*
- Capture every decision as it's made and update the overview issue's Design Decisions section immediately

### What to Cover

Work through these areas in order, skipping any the dev has already decided:

1. **Data model** — new fields, new models, schema changes, relations
2. **Backend / <backend-compute>** — new mutations/queries, new backend functions or changes to existing ones, IAM, env vars
3. **Service layer** — new or modified methods in `<service-layer-path>`
4. **Frontend** — new routes, components, UI flows, role visibility (e.g. <role-a> vs <role-b>; a project may have any number of roles)
5. **Auth & access control** — which <auth-system> groups can do what
6. **Edge cases & error states** — what happens when things go wrong
7. **Out of scope** — explicitly name what this feature does NOT do to prevent scope creep later
8. **Cross-repo contract & release order** — only for features that span repos: what the contract between the repos is, and which side ships first. See **Features that span repos** in Phase 3.
9. **The path to `main`** — how the feature goes live piece by piece: what ships first, what users see after each merge, and what stays hidden until when. See **Every sub-issue ships to `main` on its own** in Phase 3. Settle this before writing sub-issues, because it decides where they split.

The first seven areas are also the **horizontal decomposition axis** — keep them in mind, because when a capability is too big for one sub-issue you'll split it along these layer lines (see Phase 3).

### Update Cadence

After each major decision point (a resolved question that changes the spec), ask:

> "Want me to update the GitHub issues now?"

Default to yes if the dev doesn't respond explicitly. Never batch more than 2–3 decision points without offering an update. Capture decisions in the **session-local working draft** as they land (see Goal), then push to GitHub via `gh` after each batch — GitHub is authoritative, the draft is just scratch to keep `gh` round-trips down.

---

## Phase 3 — Decomposition & GitHub Structure

### The overview issue is a lean hub, not a spec dump

The overview issue body contains **only**:
- **Background, Goals, Non-Goals**
- **Design Decisions table** — the audit trail of every decision made during planning
- **Implementation Order table** — sub-issues with dependencies, parallelism notes, and what's live after each merge
- **Links to all sub-issues**

All heavy detail — data model, service-method signatures, <backend-compute> actions, frontend specifics, auth rules, edge cases — lives in the **sub-issues**, never in the overview. A well-formed overview is small and stays small even for a 20-sub-issue feature.

### Hard rule: the 64KB body limit

GitHub's issue body hard limit is **65,536 characters**. No issue body may approach it.

- **Soft cap — split now: ~50,000 chars.** When any body (overview or sub-issue) reaches ~50K, split detail into additional sub-issues. Never let a body ride toward 64K; the 50K trigger leaves headroom for later in-place edits to unmerged issues.
- **Target per sub-issue: ~15–25K.** This is the reviewability sweet spot, not just the safety one. Well-scoped sub-issues sit comfortably here.
- **Split, never truncate.** If a body is getting large, splitting into more sub-issues is *mandatory, not optional*. Silently dropping or summarising detail to fit is banned — a truncated issue is a desync source.

Since there is no local file to `wc -m`, measure the drafted body **before** creating the issue, and confirm after:

```bash
# Confirm a created/edited issue body is under the soft cap
gh issue view <number> --repo <org>/<repo> --json body --jq '.body | length'
```

### Every sub-issue ships to `main` on its own

There is no overview or feature branch. The overview is an issue that plans and tracks the work, and nothing more. Each sub-issue branches from `main`, is tested on its own preview deployment, and merges to `main` before the next one that depends on it starts. In many repos that merge is a production release (`sdd.md` → **Preview and release** says what it does here).

So plan the feature as a series of releases. Ask this of every sub-issue:

> **If we merged this one and stopped, would production be fine?**

If the answer is no, the split is wrong. Fix it here, because the build can't.

- **Order it so each merge is safe.** Something that is used ships before the thing that uses it.
- **Keep unfinished work out of reach, the simplest way that works.** Usually that means the link, route or call that exposes it ships in the last sub-issue. Use a feature flag only when that can't work: when it changes something users already rely on, or has to be turned on for some people first. If you use one, name it, say who has it on, and plan the sub-issue that removes it.
- **Hidden isn't protected.** A page with no link and an endpoint nobody calls are still reachable. Auth ships in the same sub-issue as the surface it guards, never later.
- **Migrations work with the code already running.** The old version may still be serving while the migration runs, and a rollback puts it back without undoing the migration.
- **Changing or removing something in use takes more than one sub-issue:** add the new shape, move readers, writers and existing data to it, then remove the old one. This covers columns, API fields, events and stored formats. Plan the removal now as its own sub-issue, or it never happens.
- **It can be checked on its own preview.** Say what the preview needs: seed data, a role, a flag turned on. If it can't show something, say what stands in.

If a piece can't be made safe on its own, make it part of the sub-issue that completes it. If that's too big to review, raise it with the dev. Never plan a shared branch to hold it.

### How to decompose — split by seam, not by size

The size limit is a backstop, not the driver. Split along natural implementation boundaries so that **one sub-issue = one branch = one PR into `main` = one coherent unit of work that can be reviewed and released alone**. Decompose along real seams and staying under the limit falls out for free. If you're only splitting to fit the byte limit, you've under-split earlier.

Apply two axes, **in this priority order**:

**Axis 1 — Vertical (by capability). This is the default first cut.**
Slice the feature into user-facing capabilities / pillars. Each capability becomes a sub-issue with its own acceptance criteria, buildable and shippable on its own branch. Reach for this first — it produces sub-issues that map cleanly to branches and PRs.

**Axis 2 — Horizontal (by layer). Only when a capability is still too big.**
If a single capability's detail still approaches the soft cap, split *that capability* along the Phase 2 layer lines — data model, service layer, <backend-compute>, frontend — as **nested sub-issues** under it. This is a second cut, used only when the vertical slice wasn't enough on its own. Each layer still merges to `main` alone, so order them from the data model up and expose the capability in the last one.

**Cross-cutting concerns live inside the sub-issue they belong to.** Auth rules and edge cases are **not** their own sub-issues — auth for a capability is meaningless without the capability. Because each sub-issue is read in isolation (there is no local file open beside it), every sub-issue must self-contain the data-model slice, service methods, auth rules, and edge cases relevant to *its* work.

**Nesting depth: default two levels.** Overview → sub-issue is the norm. Go to a third level (overview → capability → sub-sub-issue) *only* when a single capability's own body would exceed the soft cap. Don't nest for tidiness; nest to stay under the limit.

### Features that span repos

This repo works alongside <companion-repos>. A feature that changes more than one of them is still **one feature with one overview**, but its code lives in more than one repo. A branch and a PR can't cross repos, so neither can a sub-issue.

- **One overview, in the repo that owns the contract.** Usually that's the repo that owns the data and the API. The repo that calls it gets no overview of its own.
- **Each sub-issue lives in the repo where its code lives.** Create it with `--repo` set to that repo, then link it under the overview with the same `sub_issues` call. The child's database ID comes from *its* repo: `gh api "repos/<child-org>/<child-repo>/issues/<n>" --jq '.id'`. A sub-issue never covers two repos. If it would, split it at the repo line first, then split by capability.
- **Write the contract down once, in the providing side's sub-issue.** That means the endpoints, payloads, error shapes, and any spec file the other repo copies in, which is also what the consumer builds and mocks against locally. The consuming sub-issue references it by issue number and doesn't restate it. Two copies of a contract drift.
- **Sub-issues map one to one across repos.** Cut the feature into capability slices once, then give each slice one sub-issue per repo it touches. The two sub-issues for a slice are **twins**: they cover the same capability, have exactly the same title, and each starts with a `**Twin**: owner/repo#n` line pointing at the other. Never split the two sides differently, for example two product sub-issues against one consumer sub-issue. The pairing keeps the two sides of a slice in step: the same capability, built in one go, merged in order. A slice that really needs no change on one side carries `**Twin**: none — <why>` instead, so nobody goes looking for it.
- **Twins are built together, and validated apart.** In Implementation Order, a pair takes **one row**, with both issue refs (one column per repo). Twins don't depend on each other. Dependencies are between rows. Each twin is validated in its own repo against the contract: the product twin through its own API and tests, the consumer twin against the product twin's spec, copied from the product's branch and mocked. Neither needs the other running (see `sdd:spec-implementation` → **Paired cross-repo sub-issues**).
- **Each twin carries its own acceptance criteria**, written for its own repo and checkable there alone. The product twin's are about its API ("`GET /things/{id}` returns `ownerName`; a read-only caller gets 403 on the write"). The consumer twin's are against the contract ("shows the `ownerName` the spec adds"), which its mock of the product's spec can show. Never write a criterion that needs both apps running.

**Release order: the product (the repo that owns the contract) ships first, then the repo that consumes it.** Twins are built at the same time, but they merge in this order, and the consumer merges with the spec it was built and validated against. Spec the product-side change as backward compatible (new fields optional, nothing renamed or removed), so the current consumer keeps working until its own change ships.

### The decomposition recipe

1. Draft the full spec content during the design conversation.
2. **One PR enough to ship it?** → No sub-issues; the overview holds it all, including **Shipping to main**. (If a single-PR feature's spec exceeds the soft cap, the feature is too big for one PR — that's a scoping signal, not a splitting problem. Raise it with the dev.)
3. **Otherwise** → cut **vertical** capability slices; each becomes a sub-issue.
4. **Any slice still near the soft cap?** → cut *that slice* **horizontal** by layer into nested sub-issues.
5. Push all layer / auth / edge-case detail **down** into the owning sub-issue. The overview keeps only hub content.
6. **Walk the merges in order.** After each one, is production fine if nothing else ever lands? If not, re-cut or reorder.
7. **Verify:** no body over 50K, and each sub-issue is independently buildable and releasable with its own acceptance criteria.

### Sub-issue body format

Each sub-issue body should contain:

```markdown
## Description

<What this sub-issue covers and why it exists. Its slice of the feature.>

## Data Model / Service / <backend-compute> / Frontend

<Only the layers this sub-issue touches. Field names, method signatures,
handler actions, components — enough to build without further questions.>

## Auth & Access Control

<Which <auth-system> groups can do what, for the surface this sub-issue adds.>

## Edge Cases & Error States

<How this sub-issue's behaviour degrades when things go wrong.>

## Shipping to main

- **Live after this merges**: <what users can see or do that they couldn't before, or "nothing visible yet">
- **Kept out of reach**: <what's unfinished, what hides it, and which sub-issue exposes it, or "none">
- **Existing data and callers**: <why the migration or contract change works with the version already running, or "no change">
- **Check on the preview**: <roles, seed data and flags needed, and anything the preview can't show>

## Acceptance Criteria

<3–7 outcome-level criteria. See "Writing acceptance criteria" below — user-story
shape, observable, covering this sub-issue's purpose rather than its parts.>

- [ ] ...
- [ ] ...

## Implementation Notes

<Gotchas, patterns to follow, files likely to change.>
```

Omit layer headings that don't apply. Never omit **Shipping to main**. Keep each body under the soft cap.

### Writing acceptance criteria

Acceptance criteria state **what the sub-issue delivers to its user when it's done**. They are outcomes at the altitude of the sub-issue's purpose — not a task list, and not a second copy of the detail already written above them.

**The failure mode this exists to prevent:** criteria drift down into implementation minutiae — one checkbox per field, per handler, per prop — and then every row can be ticked while the thing the sub-issue was supposed to build doesn't actually work. Granular criteria describe the parts. Nobody ever checked the whole.

#### The altitude

Each criterion should be recognisable to someone who read only the Description. Use the user-story shape — *as \<role\>, I can \<do the thing\>, so that \<outcome\>* — or a plain outcome sentence, naming the role wherever the sub-issue has a user-facing surface.

**Right altitude:**

- [ ] A <role-a> can filter the invoice list by status and see only matching rows.
- [ ] Rejecting an invoice returns it to the vendor with the reviewer's note attached, and the vendor is notified.
- [ ] As a <role-b>, I can see which of my invoices are still awaiting review without opening each one.

**Wrong altitude:**

- [ ] ~~A `status` enum column is added to the Invoice model.~~
- [ ] ~~The `handleFilterChange` prop is passed to the invoice table component.~~
- [ ] ~~`listInvoices()` accepts an optional `status` argument.~~

The wrong-altitude rows aren't wrong *facts* — they're in the wrong section. Field names, method signatures, handler actions and props belong under **Data Model / Service / <backend-compute> / Frontend**, which is where the implementer reads them. Restating them as criteria doesn't make them more binding; it turns the definition of done into a diff checklist and quietly drops the actual goal.

#### Rules of thumb

- **3–7 criteria per sub-issue.** Under 3 usually means the purpose hasn't been broken out. Over 7 is the drift — you're enumerating tasks. If you genuinely need more, you have two sub-issues.
- **Every criterion is observable.** Someone can exercise the product and answer yes or no. "The service method exists" is not observable; "the list returns the vendor's own invoices and nobody else's" is.
- **Cover the purpose, not the parts.** Read the Description, then ask: *if all of these pass, has the thing described actually been built?* If "all met" is possible while the honest answer is no, the criteria are at the wrong altitude.
- **Non-user-facing slices still get outcome criteria.** For a service-layer or migration sub-issue the "user" is the next consumer: `Every existing record is backfilled with a status of 'draft' and none are left null.` — an outcome, not "add a migration file".
- **Every criterion is checkable when this sub-issue merges.** One that only holds once a later sub-issue lands belongs to that later one. Where existing behaviour is at risk, make its survival a criterion: `Vendors see the current invoice list unchanged.`
- **Auth and edge cases earn a criterion only where they're part of the outcome.** One boundary criterion — `A <role-b> cannot reach another tenant's invoices through the filter` — beats six covering each failure branch. The branch-by-branch behaviour already lives in Edge Cases & Error States.
- **Criteria are not the spec.** If a detail only appears in the acceptance criteria, it's in the wrong place — move it up into the layer sections and let the criterion state the outcome it serves.

### GitHub Issue Operations

Use `gh` CLI only for all GitHub issue operations. Target repo: `<org>/<repo>`.

Before running any `gh` command, verify the CLI is available and authenticated:

```bash
gh auth status
```

If this fails or `gh` is not installed, do not attempt to create issues manually. Instead, tell the dev:

> "`gh` CLI is not installed or not authenticated. To enable GitHub issue creation, either:
> 1. Install it from https://cli.github.com and run `gh auth login`, or type `! gh auth login` in this prompt to run it now.
> 2. Or, I'll generate the issue bodies below so you can paste them into GitHub manually."

Then output each issue as a clearly labelled block with title, labels, and body ready to copy.

Because there is no local mirror, this fallback is the **only** backup copy of a drafted body — if `gh` is unavailable, always emit the full body for the dev rather than losing it.

---

**Labels**

Before tagging any issue, fetch the current labels from the repo:

```bash
gh label list --repo <org>/<repo>
```

Use only labels that exist in the repo — never invent label names. Apply all relevant labels to each issue. If the label list is unavailable (e.g. `gh` not authenticated), note the intended labels in the issue body as a fallback.

When the correct difficulty label isn't obvious, ask the dev.

---

**Creating the overview issue** (lean hub body — see structure above):

```bash
gh issue create \
  --repo <org>/<repo> \
  --title "<issue title>" \
  --label "<label1>,<label2>,..." \
  --body "<overview hub content>"
```

**Creating a sub-issue:**
```bash
# 1. Create the sub-issue
gh issue create \
  --repo <org>/<repo> \
  --title "<sub-issue title>" \
  --label "<label1>,<label2>,..." \
  --body "<sub-issue body>"

# 2. Link it as a child of the overview (or parent capability) issue
# IMPORTANT: sub_issue_id requires the database ID (.id), NOT the issue number.
# The API returns 404 if you pass the issue number directly.
# Use --jq '.id' to get the database ID first, then pass it as raw JSON via --input -.
# Also: do NOT use a leading slash in the path — Git Bash on Windows rewrites it as a filesystem path.
CHILD_DB_ID=$(gh api "repos/<org>/<repo>/issues/<child_number>" --jq '.id')
echo "{\"sub_issue_id\":$CHILD_DB_ID}" | gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "repos/<org>/<repo>/issues/<parent_number>/sub_issues" \
  --input -
```

For a third nesting level, the "parent" in step 2 is the capability sub-issue, not the overview.

**Updating an existing issue:**
```bash
gh issue edit <number> \
  --repo <org>/<repo> \
  --body "<updated body>"
```

> **In-place edits are only for issues whose work is not yet merged.** Once a sub-issue's work has shipped, do not rewrite its body — amend it. See the **Spec Revision** skill (`sdd:spec-revision`).

After creating the overview issue, record its number in the Design Decisions / Implementation Order tables as you create each sub-issue. After creating each sub-issue, add it to the overview's implementation order table and link section.

### Issue Naming Convention

**Character rule**: use only standard keyboard characters in issue titles. Do not use `—` (em dash) or `→` (arrow). Use `-` as a separator and `to` or `>` in place of arrows.

**Overview issue** - concise, type-prefixed:
- `feat: saved filters`
- `enhancement(architecture): queue-based imports`
- `fix: form status race condition`

**Sub-issues** - include the overview title, then a dash and a specific scope:
- `feat: saved filters - service layer update`
- `feat: saved filters - frontend filter ui`
- `docs: saved filters - documentation and dev onboarding`

---

## Phase 4 — Implementation Order

If the feature has no sub-issues, skip this phase — the overview issue is the implementation plan and a single PR into `main` covers everything.

Before closing out the planning session, define the order in which sub-issues should be completed. This is also the order they reach `main`. Record it in the overview's Implementation Order table, with a one-line rationale for each dependency and what's live after each merge.

Example:
```
1. #42 service layer update — must exist before any UI or backend can reference new paths. Live after: nothing visible, no caller yet
2. #43 backend mutation update — depends on new service layer; unblocks frontend. Live after: nothing visible, endpoint is guarded and unused
3. #44 frontend filter ui — depends on backend mutation. Live after: users can filter
4. #45 documentation — can run in parallel with #44. Live after: docs published
```

This order is what the implementer (Claude) will follow. A sub-issue starts only once everything it depends on is in `main`, so a long chain is slow: prefer sub-issues that don't depend on each other. If one can be done in parallel with another, note it explicitly. Parallel sub-issues can merge in either order, so each must be safe without the other.

---

## Phase 5 — Final Review

When the dev signals the conversation is wrapping up ("I think this is good", "that covers it", etc.), close out with **one** pass: the mechanical check below.

There is no separate gap-assessment step. In practice the gaps worth having are found during implementation, where the codebase is open in front of you and answering one costs a sentence — and the implementation skill is already built to stop rather than improvise when the spec doesn't say (`sdd:spec-implementation`, Step 5's spec-vs-reality pass and Step 6's rules). A fresh-eyes audit ahead of the build produced a table the dev worked through twice: once here, once again for real when the code disagreed with it.

What that shifts onto this pass: the checklist below is now the whole gate. Run it honestly rather than ticking it.

### The mechanical check

Structural facts about the spec, checkable without judgement:

- [ ] Every sub-issue has an Acceptance Criteria section with 3–7 outcome-level criteria — no implementation-detail checkboxes (see **Writing acceptance criteria**)
- [ ] For each sub-issue: if every criterion passed, the thing its Description promises would actually be built
- [ ] Every sub-issue (or the overview, if it has none) has a filled-in **Shipping to main** section
- [ ] Reading Implementation Order top to bottom, production is fine if work stops after any row
- [ ] Nothing in use is changed or removed in the same sub-issue that adds its replacement, and every temporary flag or old shape has a sub-issue that removes it
- [ ] Implementation Order is filled in, and every dependency has a stated rationale
- [ ] Cross-repo features only: each sub-issue is in the repo where its code lives, the contract is written in one place (the product twin), every sub-issue has a `**Twin**:` line that points back at it (or `none — <why>`), and each pair is a single Implementation Order row
- [ ] Every sub-issue is linked under the overview (`gh api .../sub_issues` returns them all)
- [ ] No body exceeds the ~50K soft cap:
      `gh issue view <n> --repo <org>/<repo> --json body --jq '.body | length'`
- [ ] The overview carries only hub content — no data model or service detail that belongs in a sub-issue
- [ ] Everything decided in this conversation is pushed to GitHub, not sitting in the session-local draft

Fix anything failing here before you call the spec ready.

### The one gap a checklist won't catch

**A decision this conversation actually made that never made it into an issue.** You will read straight past it — you remember the decision, so the issue reads complete to you. It's the only class of gap that reliably survives into the build, because the implementer has no way to know something is missing.

Go back over the Design Decisions table and ask of each row: does the sub-issue that depends on this say so, in its own body, to someone who wasn't here? Then the reverse — anything the two of you settled verbally that never became a row at all.

The test is whether an **intent** exists that the issues fail to carry. A detail nobody decided, because nobody needed to, is not a gap; that one belongs to the implementer, who will pick something reasonable and flag it if it isn't.

### Then close out

1. Do a final pass over the overview and all sub-issues via `gh` to confirm they're complete and self-contained
2. Confirm with the dev: *"Overview and sub-issues are finalized. Ready for implementation — anything the spec turns out not to answer, I'll raise when we hit it in the build rather than guessing."*

---

## Overview Issue Body Template

```markdown
# <Feature Name>

**Status**: planning | ready | in progress | complete
**Spec Mode**: implementation-ready
**Date Started**: YYYY-MM-DD

---

## Background

<Why this feature is being built. What problem it solves. Who asked for it.>

## Goals

- ...

## Non-Goals

- ...

---

## Design Decisions

Record every decision made during the planning conversation. This is the audit trail.

| Decision | Choice Made | Rationale |
| -------- | ----------- | --------- |
| ... | ... | ... |

---

## Implementation Order

Each sub-issue merges to `main` on its own, in this order:

| # | Sub-Issue | GitHub | Depends On | Can Parallel With | Live After Merge |
|---|-----------|--------|------------|-------------------|------------------|
| 1 | ... | #... | — | — | ... |
| 2 | ... | #... | #... | — | ... |
| 3 | ... | #... | #... | #... | ... |

<!-- Cross-repo feature: replace the GitHub column with one column per repo, put each twin pair on one row, and write cross-repo refs in full (owner/repo#n). -->
**Repos**: <only for cross-repo features: which repo provides the contract, which consumes it>
**Release order**: <only for cross-repo features: twins built together, each validated in its own repo against the contract; product merges first (backward compatible), then the consumer>


---

## Sub-Issues

- #... — <title>
- #... — <title>

---

## Open Questions

| Question | Status | Resolution |
| -------- | ------ | ---------- |
| ... | resolved / unresolved | ... |
```

> Detailed spec content (data model, service methods, <backend-compute> actions, frontend, auth, edge cases) does **not** go in the overview — it lives in the sub-issue bodies. The overview is the hub that links and orders them.
