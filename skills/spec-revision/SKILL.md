---
name: spec-revision
description: "Change a finalized spec, mid-implementation or after shipping. Unmerged specs are edited in place; merged specs are amended, never rewritten. Use for \"revise the spec\", \"the spec is out of date\", \"requirements changed\", \"we need to change a spec mid-build\"."
---

# Spec Revision Mode

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo isn't set up. Say so, offer `/sdd:init`, and stop.
> - **Workflow adjustments:** that section holds this repo's own changes to the workflow. Where one names this skill or conflicts with it, the adjustment wins.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## Entry Trigger

Load this file when a spec needs to change **after it was finalized** — typically mid-implementation, or after work has shipped. Triggers include:
- "we need to revise the spec"
- "the spec is wrong / out of date"
- "we need to change a spec mid-build"
- "requirements changed, update the spec"
- discovering during implementation that the issue no longer matches reality

Acknowledge entry with: **"Spec revision mode active."** Then determine merge status (Step 1).

---

## Goal

Change a spec **without destroying the record of what was approved and shipped.**

GitHub issues are the single source of spec truth (see `sdd:spec-planning`). A merged issue is also the historical record of what was actually built and signed off. The whole point of this mode is to keep those two roles from colliding: plans that haven't shipped can be rewritten freely; specs that have shipped must be amended, not overwritten.

Mirror how we treat code: you don't rewrite a merged PR, you open a new one. Same for specs.

---

## Step 1 — Determine Merge Status (the deciding question)

The one question that routes everything:

> **Has the sub-issue's work been merged?**

Find out before touching anything:

```bash
# Is the issue still open, and does it have a merged PR against it?
gh issue view <number> --repo <org>/<repo> --json state,title,url
gh pr list --repo <org>/<repo> --search "<number>" --state merged --json number,title,mergedAt
```

Also confirm with the dev if the tooling is ambiguous: *"Has the work for #N already been merged, or is it still an unshipped plan?"*

- **Not yet built (still a plan / open, no merged PR)** → **Revise in place** (Step 2).
- **Already merged (shipped behaviour)** → **Analyse impact (Step 3), then amend (Step 4)**.

If a change spans several sub-issues, split it: apply Step 2 to the unmerged ones and Steps 3–4 to the merged ones, per issue.

### Learning-mode specs have a second thing to check

If the issue carries `**Spec Mode**: learning` (see `sdd:spec-planning-learning`), a revision can invalidate an **approved design** as well as the spec. The design may be on another issue: a sub-issue's `**Design**: #<n>` line names it. Check that issue's gate before editing:

```bash
gh issue view <design-issue-number> --repo <org>/<repo> --json comments \
  --jq '[.comments[] | select(.body | startswith("## Design"))]
        | map({author: .author.login, at: .createdAt, kind: (.body | split("\n")[0])})'
```

- **No approved design yet** → revise normally. Nothing has been designed against it.
- **A design is approved, and the revision touches a requirement or constraint the design relies on** → the approval no longer covers the design. Edit the spec, then post a `## Design Changes Requested` comment on the design issue naming the changed requirement. On a program that reopens the gate for every sub-issue pointing at that design, so tell the dev which ones are affected. Do not silently leave a stale approval standing — `sdd:spec-implementation` reads it as a green light.
- **A design is approved and the revision doesn't touch anything it depends on** → revise, and say so in a comment so nobody re-litigates the design over a background edit.

Never edit the requirement a design was approved against without saying so. The approval comment is a record of a decision made under stated conditions; changing the conditions underneath it quietly is how the record stops being true.

---

## Step 2 — Revise In Place (unmerged work)

The issue is still a blueprint. Nothing has been built against it, so rewriting is free and correct.

1. Pull the current authoritative body from GitHub (never from a stale local draft):
   ```bash
   gh issue view <number> --repo <org>/<repo> --json body --jq '.body'
   ```
2. Edit it. You may use a **session-local working draft** in the scratchpad to batch edits cheaply (see `sdd:spec-planning` → Session-local working draft), then push once.
3. Write the revised body back:
   ```bash
   gh issue edit <number> --repo <org>/<repo> --body "<revised body>"
   ```
4. Re-check the body stays under the **~50K soft cap**. If the revision pushes it over, split detail into a new sub-issue rather than truncating (same rules as `sdd:spec-planning` → Decomposition).
   ```bash
   gh issue view <number> --repo <org>/<repo> --json body --jq '.body | length'
   ```
5. If the revision changes dependencies, ordering or what's live after a merge, update the issue's **Shipping to main** section and the **overview issue's** Implementation Order table too. Then walk the remaining merges again: after each one, is production still fine if nothing else lands?
6. Record the change in the overview's **Design Decisions** table (what changed and why) — the audit trail should show the plan moved.

---

## Step 3 — Analyse Blast Radius (merged work only)

The behaviour being changed has shipped, which means things depend on it. Find out what before writing the amendment.

```
subagent_type: sdd:spec-impact-analyst
prompt: |
  Repo: <org>/<repo>
  Merged issue being amended: #<n>
  Intended change: <one paragraph describing what the dev wants to change and why>
```

The agent reads the original issue, the PR that shipped it, and the code that PR produced, then traces consumers. It returns `CODE IMPACT`, `SPEC IMPACT`, `CONTRACT SURFACES`, and `MIGRATION NEEDED`.

**Verify before you rely on it.** Spot-check the cited paths — a consumer that isn't really there sends the dev hunting for nothing, and a blast radius that reads bigger than it is will scare off a change that was fine.

### What the report changes

- **`SPEC IMPACT` on unbuilt sub-issues is the one to watch.** A sub-issue specced against the old behaviour but not yet built breaks nothing today — it just quietly becomes wrong, and someone builds it six weeks from now against a spec that no longer holds. Those issues need their own revision (Step 2, in place — they're unmerged), and the amendment should say so.
- **`Breaking` code consumers** belong in the amendment's Implementation Notes. The implementer needs to know what else moves.
- **`MIGRATION NEEDED`** means the amendment needs acceptance criteria covering existing records, not just new ones.
- **`CONTRACT SURFACES`** may mean the change needs to be additive rather than a replacement. Raise it with the dev before drafting — it can change the shape of the whole amendment.

Show the dev the impact summary before drafting:

> "Before I write the amendment: this change touches N code consumers and M other sub-issues, one of which (#52) isn't built yet and assumes the current behaviour. Want me to fold all of that into the amendment scope, or handle #52 separately?"

If the analysis comes back empty, say so — a contained change is good news and worth stating plainly.

---

## Step 4 — Amend (merged / shipped work)

The issue is the historical record of what was approved and shipped. **Do not rewrite its body.** Amend it instead.

1. **Create a new amendment sub-issue** under the same overview, titled:
   ```
   <feature> - rev: <scope> (amends #N)
   ```
   Example: `feat: invoice approvals - rev: notify vendor on reject (amends #271)`.

   The amendment body is a normal sub-issue body (see `sdd:spec-planning` → Sub-issue body format): Description (what's changing and why vs. what #N shipped), the affected layers, Auth, Edge Cases, **Shipping to main**, its **own Acceptance Criteria**, and Implementation Notes.

   ```bash
   gh issue create \
     --repo <org>/<repo> \
     --title "<feature> - rev: <scope> (amends #N)" \
     --label "<label1>,<label2>,..." \
     --body "<amendment body>"
   ```

2. **Link the amendment under the overview** (same sub-issue linking as planning — use the database ID, not the issue number):
   ```bash
   CHILD_DB_ID=$(gh api "repos/<org>/<repo>/issues/<amendment_number>" --jq '.id')
   echo "{\"sub_issue_id\":$CHILD_DB_ID}" | gh api \
     --method POST \
     -H "Accept: application/vnd.github+json" \
     "repos/<org>/<repo>/issues/<overview_number>/sub_issues" \
     --input -
   ```

3. **Add the single pointer line to the top of the original issue #N.** This is the *only* edit ever made to a merged issue body:
   ```bash
   # Prepend the pointer, preserving the rest of the original body verbatim
   ORIG=$(gh issue view <N> --repo <org>/<repo> --json body --jq '.body')
   printf '> ⚠️ Amended by #%s\n\n%s' "<amendment_number>" "$ORIG" \
     | gh issue edit <N> --repo <org>/<repo> --body-file -
   ```
   Do not change anything else in #N. The original acceptance criteria and detail stay frozen as the record of what shipped.

4. **Update the overview's Implementation Order + Design Decisions tables** to include the amendment and note why it was needed.

5. **Revise any unbuilt sub-issues the impact analysis flagged.** They're unmerged, so they're edited in place per Step 2. Skipping this is how a spec quietly rots: the amendment ships, nothing breaks, and the stale sub-issue detonates whenever someone gets around to building it.

6. The amendment now goes through the **normal implementation flow** — its own branch, preview and PR into `main`, exactly like any sub-issue. Its body needs a **Shipping to main** section like any other, and it's changing something already live, so check whether it has to be split into add, move over, remove (`sdd:spec-planning` → **Every sub-issue ships to `main` on its own**). See `sdd:spec-implementation`.

---

## Why (the rule behind the rule)

- A merged issue is the record of what was approved and shipped. Rewriting it makes the spec-implementation validator measure shipped code against a spec that was altered after the fact — the check becomes meaningless.
- Amendments preserve the chain: the original tells you what shipped; each `amends #N` sub-issue tells you how it evolved after. Nothing in the history is destroyed.
- This is the same discipline as code review: merged work is immutable; change stacks on top as a new reviewable unit.

---

## Guardrails

- **Never rewrite a merged issue body** beyond the one `> ⚠️ Amended by #N` pointer line.
- **Never truncate** to fit the 64KB limit — split into a new sub-issue instead.
- **Always pull the authoritative body from GitHub** before editing; a local scratch draft from a prior session is stale.
- When unsure whether work is merged, **ask the dev** rather than guessing — the cost of wrongly rewriting shipped history is high.
- **Never skip the impact analysis on a merged amendment.** An amendment that reads cleanly in isolation can still break consumers nobody remembered, and unbuilt sub-issues written against the old behaviour fail silently until someone builds them.
