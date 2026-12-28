---
name: full-review
description: "Entry point for any review of a branch or PR in a repo set up with SDD - full, code-only, security-only, or a check that the branch matches its spec. Dispatches the sdd review agents, triages their findings, then drives dev verification and fixes. Use for \"do a full review\", \"I have a PR open for this sub-issue, can you review it\"."
---

# Full PR Review

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo isn't set up. Say so, offer `/sdd:init`, and stop.
> - **Workflow adjustments:** that section holds this repo's own changes to the workflow. Where one names this skill or conflicts with it, the adjustment wins.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## Purpose

A three-part review of a sub-spec branch with an open PR. This skill is the **orchestrator**. It gathers the shared context once, dispatches three review agents in parallel, merges their reports into one table, hands the dev a step-by-step recipe for every finding so they can confirm it themselves, and drives resolution.

| Part | Agent |
|------|-------|
| Spec implementation validation | `spec-implementation-validator` |
| Code review | `code-reviewer` |
| Security review | `security-reviewer` |

All three dispatch at once. Nothing is gated behind another part — the dev sees the complete picture in one pass and decides what to fix.

The agents ship with this plugin (`sdd:<name>`) and carry their own review criteria and output contracts. This file does not restate them. When review criteria need to change, they change there.

**All three parts are pitched at the product, not the code.** Acceptance criteria are written at outcome altitude, and this review is measured the same way: does a user get the wrong thing, does stored data end up wrong or in the wrong hands, is a boundary that should stop a request missing, does it fall over at real volume. What it is *not* for is telling the dev their code could be shaped better — that noise is what makes a review get skimmed, and a skimmed review is where the missing ownership check survives. Triage steps 4 and 5 are where that bar gets enforced on the way to the table.

### The division of labour

| Agents | This session | The dev |
|--------|-------------|---------|
| Read the spec, the diff, and surrounding code | Triage the findings | Runs the repro recipes against the PR's preview |
| Produce findings, attack paths, and a step-by-step repro recipe per finding | Every code edit, every question to the dev | Reports back what they actually saw |
| Nothing else — read-only, no app, no questions | Hands the dev one grouped, role-tagged check list | Decides what merges |

This isn't a preference. An agent has no way to ask the dev to sign in as a different role and wait, and three agents editing one working tree corrupt each other's changes. **The agents never drive a browser, and by default neither does this session.** Automated browser validation costs far more context than it returns; a dev with the app already open settles the same question in seconds. The one exception: if the dev explicitly okays Playwright, this session may run the browser-side recipes itself, following **Browser validation (dev opt-in)** in `sdd:spec-implementation` (Step 8). Report each one with the agent's own outcome wording (`Vulnerable` / `Safe`, `Broken` / `Correct`) and what you actually saw.

**Git.** Committing fixes made during resolution follows **Git Permissions** in `sdd:spec-implementation`. The default is no, and commits never carry attribution.

**Every finding — `CODE` and `SECURITY` alike — arrives with a repro recipe or an entry in that agent's `NOT-TESTABLE` list.** That is the point of the split above: the agents can't run anything, so a finding is a claim until the dev reproduces it. Handing over exact steps is what lets them answer "this is real" or "no, it's guarded" in seconds instead of re-deriving your reasoning from the diff.

> The agents have no `Edit` or `Write` tool, so accidental edits are structurally impossible. They do have `Bash` for `gh` and `git`, which leaves a deliberate-misuse path open — their definitions forbid using it to write. If you ever see an agent report a file change, treat the run as compromised and start over.

---

## Entry

The dev will typically invoke this as:

> "I'm on branch `[branch]` with a PR open to merge into `main`. The feature is `[feature title]`, sub-spec `[sub-spec title]`. Can you do a full review?"

Confirm you have:
- Feature title and sub-spec title (so the validator can locate the spec)
- Enough to find the open PR (branch name is sufficient)

Then proceed to Setup.

### Single-dimension runs

If the dev asks for only a code review, only a security review, or only a spec check, run this same skill and dispatch only that agent. Everything downstream — triage, dev verification, resolution — is identical. Skip the parts of the combined report that have no findings to carry.

The three review agents are never driven directly from a bare Task call. Their output is a parsed contract, not a report a person reads, and it arrives with no triage and no resolution path.

### If this session implemented the branch

Each agent starts with a clean context, so the *analysis* gets fresh eyes either way. What doesn't is this session — it still triages, and a session that wrote the code will be inclined to explain away its own choices.

Tell the dev, then let them choose:

> "I implemented this branch in this session. The review agents will each read it cold, so their findings are unbiased — but I'll be triaging them, and I carry every assumption I made while writing this code. A separate session is the safer call. Want me to proceed here anyway?"

If proceeding, apply one rule while triaging: **do not dismiss a finding because you remember why you wrote it that way.** That memory is the bias. Downgrade a finding only on evidence you can point at in the code.

---

## Setup

Derive the shared context once, here — all three agents receive it, so none of them re-derives it and they cannot disagree about scope.

Find the open PR for the current branch:

```bash
gh pr list --repo <org>/<repo> --head <current-branch> --json number,title,baseRefName,headRefName
```

Fetch both branches, so the agents can diff them, and list the changed files:

```bash
git fetch origin <base-branch> <head-branch>
git diff origin/<base-branch>...origin/<head-branch> --name-only
```

Show the dev the changed-file list and the PR title before dispatching, so the scope is visible before any findings land.

Record these — they go into every agent prompt verbatim:

| Value | Source |
|-------|--------|
| `<org>/<repo>` | `sdd.md` |
| PR number, base branch, head branch | `gh pr list` above |
| feature title, sub-spec title | the dev |

> **Learning-mode specs carry a second input.** If the overview header says `**Spec Mode**: learning`, the design lives in approved `## Design Proposal` / `## Design Approved` comments, not in the body. They're on the issue named by the sub-issue's `**Design**: #<n>` line, or on the issue itself if there's no such line (see `sdd:spec-planning-learning`). Read them before triage: they're what a deviation is measured against, and a review that doesn't know they exist reads a correct implementation as an unspecified one. **Don't relitigate an approved design choice** — the design gate already made that call, and a reviewer overturning it after the fact defeats the point of reviewing it early. What you do flag is code that deviates from what was approved.

---

## Dispatch

Launch all three agents **in a single message** so they run concurrently. The contract lives in each agent's definition, so the prompt only carries context.

```
subagent_type: sdd:spec-implementation-validator
prompt: |
  Repo: <org>/<repo>
  PR: #<pr-number>
  Base branch: <base-branch>
  Head branch: <head-branch>
  Feature title: <feature title>
  Sub-spec title: <sub-spec title>
```

```
subagent_type: sdd:code-reviewer
prompt: |
  Repo: <org>/<repo>
  PR: #<pr-number>
  Base branch: <base-branch>
  Head branch: <head-branch>
```

```
subagent_type: sdd:security-reviewer
prompt: |
  Repo: <org>/<repo>
  PR: #<pr-number>
  Base branch: <base-branch>
  Head branch: <head-branch>
```

Do not add review instructions to these prompts. The agent definition is the single source of truth for what each one checks and what it returns; anything you add here is a second copy that will drift out of sync with it.

Wait for all three before presenting anything to the dev. Partial results invite a fix pass that a later finding contradicts.

### If an agent fails or returns nothing usable

Say so plainly, then either re-dispatch that one agent or run its criteria inline in this session. Never present a two-part review as though it were a full one — the dev is deciding whether to merge.

---

## Triage

Agent findings are claims, not facts. They come from a diff, and a diff hides context. Before the combined table goes to the dev, check each finding:

1. The cited `file:line` exists and says what the finding says it says.
2. The problem isn't already handled somewhere the agent didn't read — a guard in a parent component, validation in shared middleware, a type that makes the case unreachable.
3. Two agents haven't reported the same underlying problem from different angles. Merge those into one row, keeping both IDs.
4. **The row is routed right.** Ask of each `CODE` finding: *would the dev read the proposed fix and just say "yeah, do it"?* If yes, it's a cleanup — move it down to the cleanups list, un-ID it, and let it ride in the batch. `code-reviewer` does this sort first, but it errs toward the table; you're the second pass.
5. **It reaches the product.** This is the pass that keeps the review worth reading. A `CODE` row survives only if its Issue cell names one of: a user getting the wrong thing, stored data ending up wrong or visible to the wrong person, a boundary that doesn't stop what it should, or a failure at real data volume. "Fragile", "unclear", "could be cleaner", "should be extracted" — with no case where it actually bites — is taste. Drop it, and don't let a plausible-sounding category label carry a row whose Issue cell is really about shape.

   **`GUARD`, `DATA` and `SCALE` rows are exempt from needing a symptom**, and that exemption is the whole point of keeping a code review at all — a missing server-side ownership check on a route nobody has abused yet is exactly the finding this review exists to catch. Triage those on whether the *path* holds: does the guard genuinely not exist anywhere on the request path, does the migration really touch live rows, does that table really grow. Go read the wrapper or the middleware before dropping one. What you do not do is drop a `GUARD` row because nothing has gone wrong yet.

   `BEHAVIOUR` and `CONVENTION` rows get no exemption. Both need a real case.

6. **The repro recipe is runnable, and it can come back negative.** Every surviving row must carry one — read it as the dev will, and repair it here rather than passing it on broken:
   - Every placeholder is one the dev can actually fill (`<other-org-project-id>`, not `<the id>`), and the recipe says where to get it.
   - The steps match the code you verified in step 1. An agent that misread the route wrote its recipe against the wrong one.
   - The broken and correct results are genuinely different. If the dev would see the same thing either way, the recipe settles nothing.
   - Where the agent gave a click path for something reachable by `curl` or a DB query, swap it. A check that needs no role switch is one the dev will actually run.

   A row whose recipe you can't repair isn't dropped — it moves to the not-testable list with a line on why. Only a row that fails steps 1–5 gets dropped.

Start with the `Low` confidence rows; that's where the agents told you they were unsure. Drop what doesn't survive. Note the count of dropped findings in the summary — don't list them unless asked. Filtering silently reads as "the agents found nothing there."

**Do not apply steps 4 and 5 to `SECURITY` rows.** That agent is uncapped on purpose and its attack-path requirement is already the filter. Triage a security finding on whether the attack path *holds* — not on whether the row feels worth the dev's time. Only steps 1–3 and 6 apply there.

---

## Combined Report

One table, all three parts. Keep each agent's finding IDs (`V1…`, `C1…`, `S1…`) so a row traces back to the agent report that raised it and the dev can select fixes by ID.

Lead with spec gaps — an unmet acceptance criterion often makes the code findings around it moot.

### Spec Implementation

| ID | Criterion | Status | Notes |
|----|-----------|--------|-------|
| V1 | Short description of the criterion | Met / Partial / Missing | What's missing or wrong, if not Met |

**Verdict**: `X of Y criteria met.`

### Code + Security

| ID | Type | Severity | Category | Status | File | Issue | Proposed Fix |
|----|------|----------|----------|--------|------|-------|--------------|
| C1 | CODE | Blocking | GUARD | Unverified | `path/file.ts:42` | The boundary or behaviour that's wrong + the case that hits it | Concrete fix |
| S1 | SECURITY | HIGH | — | Unverified | `path/file.ts:87` | Short description | Concrete fix |

- **Type**: `CODE` or `SECURITY`
- **Severity**: `SECURITY` — `CRITICAL` / `HIGH` / `MEDIUM` / `LOW`. `CODE` — `Blocking` / `Non-blocking`. The two scales are deliberately different words so a row's type is readable at a glance.
- **Category**: `CODE` only — `BEHAVIOUR` / `DATA` / `GUARD` / `SCALE` / `CONVENTION`. Product-shaped on purpose: the enum is the bar, and a finding that fits none of them isn't one. `GUARD`, `DATA` and `SCALE` are the three that may be reported with no visible symptom yet.
- **Status**: both types — `Confirmed` / `Unverified` / `Unconfirmed (static analysis)` / `Not testable`. Every row starts `Unverified`, because nothing in this workflow has run the code; it moves when the dev reports back. `Not testable` is for rows the agents flagged as unsettleable by a dev check — they stay static-analysis findings and never move.

Use `—` for fields that don't apply to a finding type. Sort so everything `Blocking` or `HIGH`+ is above the fold.

### Cleanups

The `CLEANUPS` block from `code-reviewer`, passed through as a plain list:

```
## Cleanups (N) — applied as one batch unless you object

- `src/lib/upload.ts:88` — leftover `console.log` → remove
- `src/components/Row.tsx:12` — unused import `formatDate` → remove
```

These are mechanical, have one correct fix, and carry no trade-off. They're listed so the dev can veto one, not so they can approve them all. Don't give them IDs and don't fold them into the table — mixing a dead import into a table of bugs is what makes a review feel long when it isn't.

### Summary

- Spec: X of Y criteria met
- CODE findings by severity and category — call out `GUARD` / `DATA` rows separately even when they're `Non-blocking`; they're the ones with no symptom to notice later
- SECURITY findings by severity
- Cleanups: N
- Findings dropped in triage: N
- Verification: N findings with a repro recipe, N not testable — and once the dev reports back, the counts `Confirmed` / `Unconfirmed` / still `Unverified`
- One sentence on the overall quality and security posture of the diff

---

## Dev Verification

Every finding lands `Unverified` with a step-by-step recipe behind it — `REPRO` from `code-reviewer` for `C*` rows, `REPRO` from `security-reviewer` for `S*` rows. You don't run them; the dev does, against the PR's preview, or their own dev server where the preview can't show it (`sdd.md` → **Preview and release**). Never production: some recipes are exploits. Put the preview's URL in each recipe in place of `localhost`. Your job is to hand over a block they can work through top to bottom without ever opening the findings table.

Offer it before resolution:

> "Every finding came back with steps to reproduce it. Running them takes a few minutes against the preview and tells us which ones are actually real — want the block, or should I go straight to fixes?"

If they want it, reformat both agents' recipes into **one** list. Order by cost to the dev, not by severity: group by whatever role or setup they share, worst finding first within each group.

> **Signed in as `<role-b>` (any vendor account)** — 3 checks
>
> **S1 — HIGH — vendor can read another org's invoices**
> 1. Grab an invoice id belonging to a different org: `<query or admin route to get one>`
> 2. Open `<role-b-route>/invoices/<that-id>`
>
> - Vulnerable: the invoice loads with its line items
> - Safe: 403, a redirect, or "not found"
>
> **C3 — Blocking — GUARD — member can PATCH another org's project**
> 1. Copy your session cookie from devtools → Application → Cookies
> 2. Run: `curl -i -X PATCH localhost:3000/api/projects/<other-org-project-id> -H 'Cookie: <session>' -H 'Content-Type: application/json' -d '{"name":"test"}'`
>
> - Broken: `200`, and the project name changes
> - Correct: `403` or `404`, and the name is unchanged

Rules for the handoff:

- **Group by role, and say how many checks are in each group.** Switching accounts is the expensive part; a dev who signs in once and clears four checks will finish, one who signs in four times will stop after two.
- **Lead each group with the checks that need no sign-in at all** — `curl`, a DB query, a script. Those are free, so they get run.
- **Numbered steps, and every placeholder filled or sourced.** If the recipe says `<other-org-project-id>`, step 1 says how to get one. A dev who has to go find the setup themselves will find one that doesn't trigger the bug.
- **State both outcomes on every check**, in the agent's own words — `Vulnerable` / `Safe` for `S*` rows, `Broken` / `Correct` for `C*`. That's what lets the dev answer without making a judgement call you'd then have to interpret.
- **Never ask for a check that can't settle anything.** Rows in either agent's `NOT-TESTABLE` list (IAM scope, hardcoded secrets, supply chain, anything needing production volume or real concurrency) stay out of the block entirely. List their IDs in one line underneath and mark them `Not testable` in the table.
- **Don't renumber or re-ID anything.** The dev reports back by ID, and the IDs have to match the table.

Record what comes back, per finding:

**Reproduced** → `Confirmed`. It's real; the fix is not optional for a `Blocking` or `HIGH`+ row.
**Didn't reproduce** → `Unconfirmed (static analysis)`. Keep the finding if the static analysis is clear — it may be defended in a layer the reviewer couldn't see, and it's worth one line in the summary saying which. Drop it if the negative result shows the agent simply misread the code.
**Dev ran some and not others** → the rest stay `Unverified`. Say which in the summary.
**Dev skipped verification** → everything stays `Unverified`. Say so plainly. Unverified is not the same as false, and the dev is deciding whether to merge.

If a check comes back ambiguous — the dev saw something neither outcome describes — that's a bad recipe, not a bad finding. Rewrite it once with what their report tells you, and hand it back. If it's ambiguous twice, mark it `Not testable` and move on.

## Resolution

After the combined table is output, ask the dev **one** question covering both lists:

> "I'll apply the N cleanups as a batch — say if you want any of them left alone. Beyond that, which finding IDs do you want the recommended fix for? I'll handle those in one pass and we'll work through the rest one by one."

The cleanups list is pre-sorted for exactly this: it exists so the dev never has to read a long table and tell you to handle the obvious ones. Silence on a cleanup means yes.

**Batch fixes**: apply the cleanups plus all selected fixes in one pass without further discussion, then run Post-Fix Validation across everything touched before moving on.

**One-by-one**: for each remaining issue, Claude leads:
1. Re-state the issue clearly
2. Explain why the fix may not be straightforward, or ask what approach the dev prefers
3. Agree on the fix before writing any code
4. Apply it
5. Run Post-Fix Validation for that finding before moving to the next

Do not jump ahead. Finish one issue completely before raising the next.

Fixes are applied here, in this session — never by an agent. Parallel edits to a shared working tree corrupt each other, and a fix decided inside an agent's context can't be discussed with the dev.

---

## Post-Fix Validation

After applying fixes, validate before marking any finding resolved. A re-check on the preview only counts once the fix is pushed and the preview has redeployed.

**Spec gaps (`V*`)**: re-check the criterion against the changed code, end to end — criteria are outcome-level, so tracing one layer isn't enough. Only `Met` closes it.

**CODE fixes**: typecheck, lint, and build must pass, and so must the tests covering the changed path (commands in `CLAUDE.md` → **Verification Commands**). Then, for anything that was `Confirmed`, **re-issue the same repro recipe** — the one the dev already ran — and mark it resolved only when they report the *correct* result this time. Same steps, same wording; a fresh recipe means you're testing a different thing than they tested before.

**SECURITY fixes**: a fix does not close a `Confirmed` finding on your say-so. Re-issue the original repro recipe with the same Vulnerable/Safe framing and mark it resolved only when the dev reports the exploit is blocked.

**Findings that were never reproduced**: an `Unconfirmed (static analysis)`, `Unverified`, or `Not testable` finding closes on code review once the fix is in — note in the summary that it was never reproduced, so the dev knows what the fix rests on.

Hand the whole re-check list over in one block rather than one route at a time, grouped by role exactly as in Dev Verification. The dev is switching auth roles to do this; batching respects that.

If the same finding survives **3 fix-and-hand-back rounds**, stop the loop. Summarise what was tried each round, say what you can't determine from the code alone, and ask for the specific runtime evidence you need — console output, network response, error text.
