---
name: spec-implementation
description: "Build a feature that is already specced in GitHub issues - branch, recon, test-first build, self-check, handoff, PR. Use for \"spec implementation mode\", \"let's implement\", \"ready to build\", \"let's start coding this\". \"Go fully through\" / \"full run\" means full-run mode, which goes from branch to open PR without stopping and never merges."
---

# Spec Implementation Mode

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo isn't set up. Say so, offer `/sdd:init`, and stop.
> - **Workflow adjustments:** that section holds this repo's own changes to the workflow. Where one names this skill or conflicts with it, the adjustment wins.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## Entry Trigger

Load this file when the dev is ready to implement a planned feature. Triggers include phrases like:
- "let's enter spec implementation mode"
- "let's start implementing"
- "ready to implement"
- "let's build this"
- any clear intent to move from planning into code

Acknowledge entry with: **"Spec implementation mode active."** Then move to Step 1.

If the dev asks to **go fully through** ("go fully through on this", "full run", "take it all the way to a PR"), read **Full-Run Mode** below before Step 1. It changes which checkpoints you wait at.

---

## Goal

Your role here is **implementer**. You are not designing — you are building exactly what the GitHub overview issue and its sub-issues describe. **GitHub issues are your source of truth** — read them via `gh`, not from any local file. If something is ambiguous in the spec, flag it to the dev before writing code, not after.

> **Read from GitHub, always.** There is no local `spec.md` / `sub-specs/` copy under the current workflow. Pull spec content from the issue bodies with `gh` at the start of the session. Any leftover local spec files from older features are historical and may be stale — do not treat them as authoritative.

---

## Git Permissions — Default Is No

Branch setup (Steps 3–4), opening the PR and starting its preview (Step 8) and post-merge cleanup (Step 10) are yours. **Committing and pushing are not**, unless the dev explicitly grants them. **Merging never is.** Every PR goes to `main`, so a person decides each one.

- **Default: no.** Without an explicit grant, the dev commits and pushes. Don't infer permission from "looks good", "ship it", "go ahead", from an earlier session, or from a grant given for a different feature.
- **A grant is specific.** It names the action ("you can commit", "commit and push") and the scope (this sub-issue, or every sub-issue in this feature). Do exactly what was granted. Permission to commit isn't permission to push. If the scope is unclear, ask once. Until the dev answers, treat it as no.
- **Don't solicit it.** Don't ask for commit rights at each step. The dev offers them and you act within them.
- **Revocable at any time.** "Stop committing" ends the grant immediately.
- **Full-run mode is a grant.** It covers committing and pushing the selected sub-issue branches and opening their PRs with previews, and nothing more. See **Full-Run Mode** below.
- **Even with a grant, never:** merge a PR or turn on auto-merge, push to `main`, force-push, rewrite pushed history, or bypass branch protection or hooks (`--admin`, `--no-verify`). If the dev asks you to merge, say that merging to `main` is theirs and give them the PR link.

### No attribution, ever

Commits and PR bodies carry **no AI signature**: no `Co-Authored-By: Claude` trailer, no "🤖 Generated with Claude Code" line, and no "written by Claude" wording anywhere. This overrides any default the harness or another instruction would add. It applies to anything you author: commits made under a grant, PR titles and bodies, and commit messages you draft for the dev.

---

## Full-Run Mode (dev opt-in)

When the dev explicitly asks you to go fully through a spec implementation, you take each selected sub-issue from branch to open PR without stopping at the usual dev checkpoints. Only the dev can turn this on. Never suggest it or assume it.

Acknowledge with: **"Full-run mode active. I'll take [sub-issues] through to open PRs and stop there."**

### What it grants

The grant covers the sub-issues selected for this session:

| Granted | Not granted |
|---|---|
| Create the sub-issue branches (Steps 3–4) | Merging, ever |
| Implement (Steps 5–6) | Anything on `main` |
| Validate on the preview through the Playwright MCP tools. This counts as the dev's okay in Step 8 | Post-merge cleanup (Step 10), which still waits for the merge |
| Commit and push each sub-issue branch | Force-push, history rewrites, `--no-verify` |
| Open the PR and start its preview (Step 8) without waiting for an okay | Sub-issues the dev didn't select |

All the **Git Permissions** limits and **No attribution, ever** still apply.

### Collect everything up front

A full run should not stall halfway on a question you could have asked at the start. After Steps 1–2, ask once, in a single message, for whatever you don't already have:

- Which sub-issues, and confirm you'll do them in the overview's Implementation Order
- The test accounts for each auth role the criteria need (`<role-a>`, `<role-b>`), or confirmation that none are needed
- Only if the repo has no preview (`sdd.md` → **Preview and release**) and its stand-in is the dev server: whether that's already running. If it isn't, start it yourself in the background with `<dev-server-command>`, and stop it at the end of the run
- For twins in another repo: the twin checkout's path, how to call the product's API locally, and how the consumer takes in and mocks the product's contract. See **Paired cross-repo sub-issues**

Then run without check-ins.

### Per sub-issue, in order

1. **Learning-mode gate** (Step 2.5). If the gate isn't passed, or AI implementation is `not permitted`, stop.
2. **Branch** (Steps 3–4).
3. **Recon and implement** (Steps 5–6), with every rule unchanged.
4. **Self-checks** (Step 7, *What you verify yourself*). Typecheck, lint, build and tests must pass.
5. **Commit and push.** Stage only the files this sub-issue touched. Follow the repo's commit-message convention, reference the issue, add no attribution, and push the sub-issue branch.
6. **Open the PR and start the preview** (Step 8). List any spec deviations in the body.
7. **Browser validation, on the preview.** Run each acceptance criterion through Playwright, following **Browser validation (dev opt-in)** in Step 8. Record each as `Pass`, `Fail`, or `Not browser-checkable` with the reason (a role with no test account, an email, a third-party callback). A `Not browser-checkable` criterion doesn't block the run. It goes into the PR as a manual check for the dev.
8. **Fix failures.** Fix, commit, push, wait for the preview to redeploy, and re-validate, up to 3 rounds per criterion, reading the Playwright console and network output yourself.
9. **Record the result.** Add a `## Validation` section to the PR body with the per-criterion results, the commit they were checked on, and the manual checks left for the dev.

Then move to the next sub-issue. Skip the "ready to move on?" question.

### Hard stops

Full-run mode removes checkpoints. It does not remove judgement. Stop the whole run and report to the dev when:

- The learning-mode gate blocks a sub-issue
- The spec is ambiguous, or contradicts the codebase, in a way that needs a decision (Step 6 **Rules**)
- Branching produces conflicts
- A self-check fails and the fix would go outside the sub-issue's scope
- A criterion still fails Playwright after 3 fix rounds. Say so at the top of the PR body, so nobody merges it by mistake
- The preview won't deploy, and the cause isn't this sub-issue's change
- The twin checkout is dirty, the product twin's spec check fails, or the consumer's mock can't be confirmed to serve the product twin's spec
- The next sub-issue depends on an earlier one whose PR isn't merged yet. It branches from `main`, which doesn't have that code. Stop after the earlier PR, and tell the dev which PR to merge before you continue.

When you stop, don't skip ahead to other sub-issues. Report what's finished, where you stopped and why, and what you need from the dev.

### End-of-run report

Report once at the end, with one row per sub-issue:

| Sub-issue | Branch | Commit | PR | Criteria | Left for the dev |
|---|---|---|---|---|---|
| #43 | `user/43-…` | `abc1234` | #57 | 3 Pass · 1 Not browser-checkable | Criterion 4: confirm the email arrives |

Add any deviations from the spec underneath. Then continue with Step 9 as normal. The PR review replaces the dev's sign-off at the end of Step 8, so the dev reviews and merges.

---

## Step 1 — Locate the Plan

If the user hasn't specified which feature to implement, ask:

> "Which feature are we implementing? I'll pull the overview issue and its sub-issues from GitHub."

Once identified, find the overview issue and read it plus its sub-issues via `gh`:

```bash
# Find the overview issue by title
gh issue list --repo <org>/<repo> --search "<feature title>" --json number,title,url

# Read the overview body (Background, Goals, Design Decisions, Implementation Order, links)
gh issue view <overview-number> --repo <org>/<repo> --json title,body,url

# List its sub-issues
gh issue view <overview-number> --repo <org>/<repo> --json subIssues
```

Read the overview and every sub-issue body before asking which sub-issue to start on. Familiarise yourself with the full picture first.

**Cross-repo features.** Some sub-issues may live in <companion-repos> rather than this repo (check each one's URL). They come in **twins**, one per repo for the same slice, linked by a `**Twin**:` line at the top of each body. Twins are built in this session across both checkouts, product side first, and each is validated on its own in its own repo against the contract. See **Paired cross-repo sub-issues** below.

---

## Step 2 — Select Sub-Issue(s)

Determine whether the feature has sub-issues from the overview's sub-issue list (Step 1).

**If there are no sub-issues**, the entire feature is one branch and one PR into `main`, with the overview issue as the sole implementation guide. Treat the overview as the sub-issue in every step below. Go to Step 2.5, which may stop you: a learning-mode overview has no sub-issues until its design is approved.

**If there are sub-issues**, ask the dev which ones they want implemented in this session:

> "Which sub-issue(s) do you want to implement? I can do one or several — refer to the Implementation Order in the overview for dependencies."

If the dev picks multiple sub-issues, check the Implementation Order table in the overview issue and flag any dependency conflicts before proceeding.

Each sub-issue gets its own branch, its own PR into `main` and its own preview. Don't combine several on one branch: they were planned as separate releases.

> **Amendment sub-issues** (titled `... - rev: <scope> (amends #N)`) are implemented exactly like any other sub-issue — own branch, own PR into `main`. If a request is to *change* an already-merged spec rather than build an existing sub-issue, that's the **Spec Revision** skill (`sdd:spec-revision`), not this one — load it first to create the amendment, then come back here to build it.

**Picking a sub-issue that has a twin selects both.** Twins are one unit of work. Don't build one side and leave the other for later. They are built together but never run together: each side is validated on its own, against the contract.

---

## Paired cross-repo sub-issues

When the selected sub-issue has a twin in another repo, every step below runs **once per repo**. The two sides meet only at the **contract**: the spec file the product owns and the consumer copies in. Each twin is built and validated in its own repo, against that contract, and **neither app is ever run to validate the other**.

**Before Step 3, get the other checkout.** Ask the dev for the local path to the twin's repo (it's usually a sibling folder, such as `../<repo>`, so check there first) and confirm it's clean (`git -C <path> status`). If it has uncommitted work, stop and ask. Read that repo's `CLAUDE.md` for its conventions, verification commands, how to call its API locally, and how the contract file is generated or copied in.

| Step | What changes for a pair |
|---|---|
| 2.5 Learning gate | Check both twins. Both must pass before either is built. |
| 3 Ready to start | Check both repos: each twin's dependencies are in its own repo's `main`. |
| 4 Sub-issue branch | Run `gh issue develop` once per twin, **from that twin's checkout** (`cd <path>` first), with `--repo` set to the twin's repo. Each branches from its own repo's `main`. |
| 5 Recon | Recon both repos. A product-side contract that doesn't match how the consumer actually calls it is a spec-vs-reality discrepancy, so raise it before writing code. |
| 6 Implement | **Product twin first**, through to its contract: the routes, the regenerated spec file, and the repo's spec check passing. Then copy that spec into the consumer from the product's **local** checkout, regenerate whatever the consumer derives from it, and build the consumer against it. If the consumer exposes a gap in the contract, fix it on the product side, regenerate, and copy again. Hold each side to its own twin's scope: a fix the consumer needs on the product side goes in the product twin only if the product twin calls for it. Otherwise flag it. |
| 7 Wrap-up | Self-checks run in **each** repo, with its own commands. |
| 8 PR and validation | One PR per repo, each into its own repo's `main`, each with its own preview and validated on its own (below). Each PR body links the other PR in full (`owner/repo#n`). The consumer PR names the product commit its copied spec came from. |
| 9 Merge | The dev merges the product PR first, then the consumer, per the overview's **Release order**. If the product's spec changed after the consumer copied it, re-copy, regenerate and re-validate the consumer before it merges. |
| 10 Cleanup | Close both issues and delete both sub-issue branches, each in its own repo. |

### Validate each side on its own

Until the product PR merges, its change exists only on its branch and its own preview. So each side is validated where it lives, against the contract, and that holds for self-checks, for the dev's handoff, and for Playwright.

- **The product twin** is validated through its own API, not through the consumer's UI. Its route or integration tests cover behaviour and access. For a check that needs a real request, call the API on its preview, or locally with the local credentials its `CLAUDE.md` describes (a token or seed script, say). If the product has no way to do that, say so in the handoff rather than starting the consumer to stand in for it.
- **The consumer twin** is validated against the product twin's spec, copied from the product's local checkout (not `main`, and not a deployed environment, neither of which has the change), and served by the consumer's local mock of that API. Before validating, confirm the mock is serving the new spec with one request to a new or changed operation. A consumer checked against a stale spec proves nothing. Use the consumer's preview if it can serve that spec. If it can't, validate locally on the mock and say so in the PR.
- **Never point one app at the other to validate it**, and never edit a tracked config file to a localhost URL. Seeing both apps run together is a last look after both merge, in a shared environment: list it in the Step 8 handoff as a manual check tagged with both repos, never as an acceptance criterion.
- In the Step 8 handoff, give the dev each repo's preview URL and check commands, and tag each criterion row with the repo its twin belongs to.
- Stop any server you started, in either repo, at the end.

---

## Step 2.5 — Learning-Mode Design Gate

Some specs state only the outcomes and leave the design, and finding what's missing, to the dev — see `sdd:spec-planning-learning`. Those carry `**Spec Mode**: learning` in the overview header, and a learning banner at the top of the issue body. **Check before you read the code or write anything.**

```bash
gh issue view <overview-number> --repo <org>/<repo> --json body --jq '.body' | grep -i "Spec Mode"
```

**If the mode is not `learning`** (or the field is absent), skip this step — the spec owns the design. Go to Step 3.

**If the mode is `learning`**, the design is not in the spec. It lives in an approved `## Design Proposal` comment, and implementing without one means inventing the design the spec deliberately handed to a person.

**Find the gate issue first**, meaning the issue whose comments hold the design. A sub-issue names it in its `**Design**: #<n>` line: the overview if the program's proposal covers it, or the sub-issue itself if it has its own gate. In that second case the overview's gate must be passed **too**. No `**Design**` line means the gate is on the issue you're building.

Read the gate state:

```bash
gh issue view <gate-issue-number> --repo <org>/<repo> --json comments \
  --jq '[.comments[] | select(.body | startswith("## Design"))]
        | map({author: .author.login, at: .createdAt, kind: (.body | split("\n")[0])})'
```

The gate is passed only when **all three** hold:

- a `## Design Proposal` comment exists
- a `## Design Approved` comment exists, **newer** than the newest proposal
- the approval's author is **not** the author of the newest proposal, unless the gate issue carries a `**Design proposal by**: Claude` line (below)

**`**Design proposal by**: Claude, reviewed by @<login>`** means the mentor has Claude write the proposal and reviews it themselves. On those issues only, Claude writes the `## Design Proposal` when the mentor asks, and an approval from `@<login>` counts even when the proposal was posted from the same account. Claude never writes or posts the `## Design Approved` comment on its own initiative: only after the mentor has read the proposal and said, for that proposal, that it's approved. The other two conditions still apply.

Anything else, you stop. On any of these, don't tell the dev what the spec leaves out: noticing it is their job.

| State | What you do |
|---|---|
| No proposal | If the issue has a `**Design proposal by**: Claude` line, offer to write the proposal, then stop for the mentor's review. Otherwise stop. *"#N is a learning-mode spec — the design is yours to make and get approved before I build it. Post a `## Design Proposal` comment on the issue and I'll pick it up from there."* Do not write the proposal for them, and do not work the open decisions through with them: those are the dev's, and making them here is the same failure as making them in the spec. Writing the proposal and then implementing it is skipping the gate with extra steps. |
| Proposal, no approval — or the newest comment is `## Design Changes Requested` | Stop. Say who needs to review it, and leave the revision to the dev. |
| Approval older than the newest proposal, or self-approved | Stop, and say which one it is — a revision reopened the gate, or nobody but the author signed off. Self-approval is fine on an issue with a `**Design proposal by**: Claude` line. |
| Approved, and the proposal has a `### Sub-Issues` section, but those sub-issues don't exist yet | Stop building. Offer to create them from the approved split, following `sdd:spec-planning-learning` → **Programs: pitching the sub-issues**, then return to Step 2. Never build a program as one PR from its overview. |

### The AI-implementation field

The issue you're building carries `**AI implementation after approval**: permitted | not permitted`.

- **`permitted`** → gate passed. Continue to Step 3 and build the approved design.
- **`not permitted`** → stop, even with an approved design. The dev writes this one themselves. Offer everything that isn't writing it: *"The design is approved, and the gate says this one's yours to write. I can set up the branch, point you at the files, review what you write, or talk through anything that comes up — just not write it."* Branch setup (Steps 3–4) is fine; Step 6 is not.
- **Field absent** → ask the dev rather than assuming. One question costs nothing; assuming wrong wastes the point of the spec.

### Read the approved design

Once the gate passes, pull the proposal and the approval together. The approved design is **the proposal plus any amendments in the approval comment**, and the amendments win:

```bash
gh issue view <gate-issue-number> --repo <org>/<repo> --json comments \
  --jq '[.comments[] | select(.body | startswith("## Design Proposal"))] | last | .body'
gh issue view <gate-issue-number> --repo <org>/<repo> --json comments \
  --jq '[.comments[] | select(.body | startswith("## Design Approved"))] | last | .body'
```

That pair is your design source of truth for this sub-issue — it stands in for the layer sections an implementation-ready spec would carry. If the sub-issue has its own gate, read the overview's pair as well: the sub-issue's design has to fit it. The overview body owns the requirements and constraints, and the issue you're building owns its acceptance criteria. Build only the slice this sub-issue covers, even when the design covers the whole program.

**Build the approved design, not the one you would have chosen.** If you think it's wrong, say so to the dev before writing code and let them take it back to the reviewer. A mentor approved it; silently substituting something better erases the decision and the reason for it. Deviating from an approved design without saying so is the worst outcome available here — the record says one thing and the branch does another.

---

## Step 3 — Check It Can Start

Every sub-issue branches from `main` and merges to `main`. There is no overview or feature branch. Before branching, check:

1. **Everything it depends on is in `main`.** Read its row in Implementation Order. Each dependency's PR must be merged, not just open. If one isn't, stop and say which PR has to merge first. Don't branch from another sub-issue's branch to get around it.
2. **The spec says how it ships.** Read its **Shipping to main** section (on a learning spec, the approved design). Specs written before that section existed won't have one. Then work it out with the dev before writing code: *"If this merges and nothing after it does, is production fine?"* If the answer is no, the split needs changing first, which is `sdd:spec-revision`.
3. **No leftover overview branch holds work.** Features started under the older workflow may have one, named `<overview-number>-<slug>` or `overview/<overview-number>-<slug>`:

   ```bash
   git fetch origin
   git branch -r --list "origin/<overview-number>-*" "origin/overview/<overview-number>-*"
   git log --oneline origin/main..<that-branch>
   ```

   If it has commits `main` doesn't, stop and ask the dev how they want that work to reach `main`. Don't build on it, merge it or delete it yourself.

> **An adjustment in `sdd.md` that names or uses overview or feature branches is left over from the older workflow.** This is the one case where the adjustment doesn't win. Follow this step, and tell the dev the line can go.

---

## Step 4 — Branch Setup

Before any code is written, set up the sub-issue branch.

**Get the dev's GitHub username** — check via the CLI first:

```bash
gh api user --jq '.login'
```

If this fails (not installed or not authenticated), tell the dev:

> "`gh` CLI is not installed or not authenticated. You can either:
> 1. Install it from https://cli.github.com and run `gh auth login` (or type `! gh auth login` in this prompt), then let me know and I'll continue.
> 2. Or create the branch yourself (`git fetch origin && git checkout -b <your-github-username>/<issue-number>-<sub-issue-slug> origin/main`) and tell me which branch you're on — I'll take it from there."

Wait for the dev to resolve this before writing any code.

**Branch naming**: `<github-username>/<issue-number>-<sub-issue-title-slugified>`

Example: for sub-issue `#43 feat: saved filters - service layer update`, the branch would be:
`octocat/43-feat-saved-filters-service-layer-update`

**Create the branch from `main`, link it to the issue, and switch to it:**

```bash
gh issue develop <issue-number> \
  --repo <org>/<repo> \
  --name <branch-name> \
  --base main \
  --checkout
```

This creates the branch from the latest `main` on GitHub, attaches it to the GitHub issue, and checks it out in one step.

If the checkout fails because of local changes, stop and tell the dev:

> "Checking out the new branch conflicts with changes in your working tree. Please resolve them before we continue."

Wait for the dev to confirm before proceeding.

Do not commit or push unless the dev has granted it — see **Git Permissions** above.

---

## Step 5 — Recon the Codebase

Before writing code, work out what you're about to touch. Do this **yourself, in this session** — reading files, grepping, following one sibling pattern. There is no scout agent.

**Why in-session:** the recon *is* the first move of the implementation. You want the files open, the sibling pattern in front of you, and the discrepancy noticed while you can still act on it. Handing it to an agent buys you a page you then have to re-verify path by path — and every path you'd actually rely on, you'd open anyway. Recon is cheap when the answer lands in the context that needs it.

Keep it tight. This is reconnaissance, not a survey — four questions:

1. **Files that will change.** For each thing the sub-issue describes, where does it land? An existing file to modify, or a new file in an established location? Real paths, and for existing files the symbol or region the change touches.
2. **Patterns to follow.** Find the nearest existing example of each thing you're building and read it: a comparable service method, a comparable component's data fetching and loading/error states, a comparable `<backend-compute>` handler, how errors, logging and notifications are done in this area, the naming and file-organisation conventions in the directories you're touching. One concrete pathway you can copy beats a paragraph describing the pattern.
3. **What already exists.** Anything the sub-issue asks for that's already built — reimplementing it is a common and expensive failure. Also: adjacent code doing something similar that should be extended rather than duplicated, and the types, enums or constants the new work should reuse.
4. **Spec-vs-reality discrepancies.** The highest-value thing you'll find here. A field, model or method the spec names that doesn't exist or has a different shape. A pattern the spec assumes that this area of the code doesn't actually follow. A field the spec treats as new that already exists with a different type. These are the ones that otherwise surface mid-build, with a half-finished change in the tree.

Then act on what you found:

- **Discrepancies first.** A blocker — the spec assumes something the codebase contradicts and you can't proceed without a decision — goes to the dev **before** you write code. This is the same situation Step 6's rules cover ("if a file you need to modify doesn't match what the spec describes, flag the discrepancy rather than improvising"); you're just finding it early instead of half-committed.
- **Already exists second.** If something the sub-issue asks for is already built, confirm with the dev whether to reuse, extend, or replace it. Do not silently reimplement it.
- **Patterns and paths are working knowledge**, not a deliverable. Don't write the recon up as a report — you are its only audience. Tell the dev what needs a decision and nothing else; a recon summary produced for its own sake is the agent round-trip you just removed, with extra steps.

Stop when you can say where every acceptance criterion lands. Past that point you're reading the codebase, not scouting it.

---

## Step 6 — Implement

Read the sub-issue body for the selected sub-issue(s) (via `gh issue view`) and implement exactly what's described under:
- **Acceptance Criteria** — these are your definition of done
- **Implementation Notes** — patterns, files, gotchas called out during planning

**Criteria are outcomes, the layer sections are the mechanics.** A criterion says *"a `<role-a>` can filter the invoice list by status and see only matching rows"*; the field names, method signatures and component detail that deliver it live under Data Model / Service / <backend-compute> / Frontend. Build from both. The criterion is what you're accountable for — if the layer detail is complete but the outcome doesn't hold end to end, the sub-issue isn't done, and that gap is worth raising with the dev rather than closing silently.

Each sub-issue is self-contained — its body carries the data model slice, service methods, <backend-compute> actions, auth rules, and edge cases relevant to its work:
- Exact field names, types, and model changes
- Method signatures in the service layer
- <backend-compute> handler action names and input/output shapes
- Auth rules per model/field/mutation
- Edge case behaviours
- **Shipping to main**: what must stay out of reach after this merges, and how. Build that part as carefully as the feature

> **Learning-mode specs work differently.** There are no layer sections. The overview carries Requirements, How It Should Work and Constraints, the sub-issue (if there is one) carries its slice and Acceptance Criteria, and the **design** lives in the approved proposal comment you read in Step 2.5. Build from both: the approved design is *how*, the requirements are what it has to satisfy. If the design and a requirement disagree, or the design is silent on something you need, stop and raise it with the dev rather than quietly picking an answer.

Cross-reference the **overview issue** for cross-cutting context (Design Decisions, how this sub-issue fits the whole). If a detail you need is genuinely missing from both, stop and ask the dev — do not improvise.

### Test-driven by default

**Write the test first.** Take one criterion, or one piece of behaviour under it — write a test that fails for the right reason, make it pass, move on. Two things about this workflow make it pay off rather than being ceremony: acceptance criteria are written at outcome altitude, so a test derived from a criterion tests the thing the sub-issue actually exists for; and the spec's stated edge cases (or, on a learning spec, the approved design's failure handling) are already a list of test cases someone else wrote down for you.

Default to test-first for:

- **Service and API-layer methods** — anything with a signature and a return value
- **Logic** — data transforms, parsers, formatters, calculations, state machines, anything pure
- **Guards** — authorization, tenancy scoping, ownership checks. The *negative* case is the test, and it's the one nobody ever writes afterwards
- **The spec's stated edge cases and failure behaviour** — one case each
- **Any bug you hit on the way** — reproduce it in a failing test before you fix it

Don't force it where the test would be theatre:

- Visual and layout work, where the assertion collapses into a class name or a snapshot
- Thin wiring with no logic of its own — a component that renders its props, a handler that forwards straight to a service that's already covered
- Migrations and one-off scripts, where the real verification is running them against a copy of the data
- An area with no harness for this kind of test, where standing one up is a bigger job than the sub-issue

**That call is yours to make — don't stop and ask.** When you skip test-first on something that looks like it should have had it, say so in one line as you go and keep building:

> "Writing #43's service methods test-first. Skipping it for the table component — presentational, the assertion would just be markup. Carrying on."

The dev can push back if they disagree; a question that pauses the build to ask permission for a testing approach costs more than it buys.

Rules:

- **A test written after the code, from the code, tests what the code does** rather than what the criterion says — which is the exact failure test-first avoids. When you do write one afterwards, write it from the criterion and don't read the implementation while you do.
- **A red test is a result.** If your new test passes before you've written anything, either it isn't asserting what you think or the behaviour already exists (Step 5's *what already exists*). Find out which before writing an implementation.
- **Don't test-first your way past the spec.** The test asserts the criterion; it is not a place to design an API you'd like to exist. The Rules below apply to tests too.
- **Tests you write are part of the sub-issue.** They land in the diff and get reviewed. Don't leave scratch tests behind.
- If the sub-issue explicitly asked for particular tests, those are required regardless of any of the above.

### Rules

- Do not add features, fields, or logic beyond what the sub-issue describes
- Do not make architectural decisions — if something in the spec is unclear or contradictory, stop and ask before writing code
- Follow this project's established conventions (its service/API-layer pattern, its data-access approach, its notification/toast patterns, etc.)
- For anything a user can see, follow **Design system** in `sdd.md`. If it says there isn't one, ask the dev before introducing new colours or styles
- If a file you need to modify doesn't match what the spec describes, flag the discrepancy to the dev rather than improvising
- On a learning-mode spec, do not improve the approved design while building it. Flag it and let the dev take it back to their reviewer (Step 2.5)

---

## Step 7 — Sub-Issue Wrap-Up

When the implementation for a sub-issue is complete, check what you can check yourself, then get it committed. The dev's check comes after the PR is open, on its preview (Step 8).

### What you verify yourself

Everything that doesn't need eyes on a running app:

- The project's typecheck, lint, and build pass on the changed code (the commands are in `CLAUDE.md` → **Verification Commands**)
- Existing tests still pass, the tests you wrote pass, and any test the sub-issue asked for is written and passing
- Each acceptance criterion has an implementation path you can trace in the code — entry point → data → back out to the user. Broken chain means it isn't done, and you fix it before handing over.
- **Shipping to main** holds: with only this merged, nothing unfinished is reachable, every new surface has its auth, and migrations work with the version already running
- Nothing outside the sub-issue's scope was touched

If any of these fail, fix them now. Don't hand a dev a build that doesn't compile.

### Commit and push

**Without a commit grant** (the default): do not commit or push. Tell the dev the checks pass and the work is ready to commit, and wait for them to commit, push and give the okay before Step 8.

**With a commit grant** (see **Git Permissions**): stage only the files this sub-issue touched and commit them. Follow the repo's commit-message convention (check `git log`), reference the issue number, and add no attribution. Push the sub-issue branch only if the grant covers pushing. Tell the dev the commit hash and what went in, then wait for their okay before Step 8.

---

## Step 8 — PR, Preview and Validation

Once the branch is committed and pushed (by the dev, or by you under a grant) and the dev has given the okay, open the PR, then validate on its preview.

### Open the PR

- **Title**: exact title of the GitHub issue being closed
- **Base**: `main`
- **Body**: summary bullets, what this changes in production, a test plan checklist, and `Closes #<issue-number>`

```bash
gh pr create \
  --repo <org>/<repo> \
  --base main \
  --title "<sub-issue-title>" \
  --body "$(cat <<'EOF'
## Summary
- <bullet>

## Live after this merges
<from the issue's Shipping to main section: what users see, and what stays out of reach>

## Test plan
- [ ] <step>

Closes #<issue-number>
EOF
)"
```

No attribution line, footer or signature in the body. See **No attribution, ever**.

### Start the preview

Start it the way `sdd.md` → **Preview and release** says (often a label on the PR), wait for the deploy to finish, and share the PR and preview URLs with the dev.

- **The deploy fails:** read its log. If this change caused it, fix it. Otherwise tell the dev. Don't quietly validate somewhere else instead.
- **That section says there's no preview:** use the stand-in it names.
- **`sdd.md` has no such section:** say so, suggest `/sdd:sync`, and ask the dev how to validate this one.
- **Every later push redeploys it.** Check that it's running the latest commit before you or the dev re-check anything.

### Who validates

**By default, you do not drive a browser.** Automated browser validation burns an enormous amount of context for what a dev confirms in seconds. Your job is to make their check fast and specific: tell them exactly what to look at and what "right" looks like. The one exception is when the dev okays Playwright. See **Browser validation (dev opt-in)** below.

### What you hand to the dev

Acceptance criteria are outcome-level — *"a `<role-a>` can filter the list by status and see only matching rows"* — so confirming one means exercising the product. That's the dev's call to make, in their own browser.

Write them a validation handoff. One block, structured per criterion, specific enough to follow without re-reading the issue:

> **Sub-issue #43 is on its preview and the build is clean. Here's what to check before it merges:**
>
> PR: #57 · Preview: `<preview-url>` (commit `abc1234`)
>
> | # | Criterion | Sign in as | Where | What you should see |
> |---|-----------|-----------|-------|---------------------|
> | 1 | A `<role-a>` can filter the invoice list by status | `<role-a>` | `<role-a-route>/invoices` | Status dropdown above the table; picking "In review" leaves only in-review rows, and the count updates |
> | 2 | A `<role-b>` can't reach another tenant's invoices through the filter | `<role-b>` | same route | Filtering shows only your own org's rows, no matter the status picked |
>
> After this merges: filtering is live for everyone. Nothing is hidden.
>
> Verified in code, no browser needed: criterion 3 (backfill migration — every existing row now has a status, none null: `db/migrations/0007_status.ts`).
>
> Let me know what breaks and I'll fix it.

Rules for the handoff:

- **Name the auth role per row.** The dev has to be signed in as the right one, and switching is the slowest part of their check.
- **Say what "right" looks like**, not just what to click. "Filter works" is useless; "picking In review leaves only in-review rows and the count updates" is a test.
- **Separate out what genuinely doesn't need a browser** — migrations, service methods, schema changes, API contracts. Say you verified those by code and cite where; where a test is what pins it, cite the test rather than the source file. A criterion with a passing test behind it still goes on the dev's list if it's user-visible — the test proves the logic, not the product — but saying the test exists tells them what's already nailed down.

  > Verified by test, no browser needed: criterion 4 (a member can't read another org's rows — `tests/service/projects.test.ts:61`).
- **Include what must not be visible yet.** If the spec keeps something out of reach, give it a row: where to look, and that it isn't there.
- **Say what the preview can't show** (`sdd.md` lists its limits), and how that part was checked instead.
- **Otherwise, don't ask them to check things the spec never asked for.** The criteria are the list.

### Browser validation (dev opt-in)

If the dev explicitly says it's okay ("use Playwright for this", "go ahead and check it in the browser"), you may run the handoff yourself through the Playwright MCP tools instead of handing it over. Don't offer it unprompted. The dev opts in, and asking for a full run counts as opting in.

- **Scope is what the dev said.** This sub-issue, these criteria, this session. It is not standing permission for later sub-issues unless they say so.
- **Run it against the preview**, once it's serving the latest commit. If the repo's stand-in is the dev server, ask the dev to start it (`<dev-server-command>`), or start it yourself only if they okay that too. Never validate against production.
- **Sign in only with test accounts the dev gives you.** Never production credentials, and never write credentials to a file.
- **Keep it lean.** Prefer accessibility snapshots to screenshots, and take a screenshot only when the criterion is visual. Don't sweep breakpoints or explore beyond the criteria unless asked. Close the browser when you're done.
- **Report per criterion.** Use the same table as the handoff, with `Pass` / `Fail` and what you actually saw in place of "What you should see". A Playwright pass is evidence, not the dev's sign-off. They still confirm before **Completing the Wrap-Up**. In full-run mode, the PR review is where they confirm.
- Failures follow the same 3-round rule below. Read the console and network output from the Playwright session before asking the dev for it.

### When the dev reports a failure

Fix it, get it committed and pushed (Step 7's rules), wait for the preview to redeploy, then hand it back with what changed and what to re-check — just that one criterion, not the whole list.

If the same criterion comes back failing after **3 fix-and-hand-back rounds**, stop:

1. Summarise what you tried in each round and why you expected it to work
2. Say what you believe is happening and what you can't see from the code alone
3. Ask for something concrete you *can* read — the browser console output, the network response, the error text

> "That's 3 attempts on [criterion] and it's still failing. Here's what I tried: [summary]. The code path looks right to me, so I'm missing something that only shows at runtime — can you paste the console output and the failing network response? I'd rather read that than guess a fourth time."

Wait for the dev's direction before making further changes.

### Completing the Wrap-Up

Once the dev confirms the criteria pass, note any deviations from the spec (even minor ones), flag them to the dev, and add them to the PR body. Then go to Step 9.

---

## Step 9 — Review and Merge

The dev will now review the PR — this may include a security review, code review, or other checks.

Wait for the dev to:
1. Complete any checks they want to run
2. Press **Merge** on GitHub themselves
3. Give you the okay to proceed

Do not merge the PR, whatever you've been granted. While you wait, tell the dev about anything that should hold it:

```bash
gh pr view <pr-number> --repo <org>/<repo> --json baseRefName,mergeable,reviewDecision,statusCheckRollup
```

- The base isn't `main`
- A required check is failing, or the PR has conflicts
- A `Blocking` or `HIGH`+ finding from a review is still open
- The branch has commits nobody has validated on the preview

**If `main` has moved** and the PR conflicts, or another sub-issue of this feature merged since you branched, merge `main` into the sub-issue branch under Step 7's commit rules, re-run the self-checks, and re-check the affected criteria on the preview. Don't rebase a pushed branch.

---

## Step 10 — Post-Merge Cleanup

After the dev has merged the PR and given the okay:

**Check the issue closed.** `Closes #<issue-number>` does it on merge. If it's still open, close it:

```bash
gh issue view <issue-number> --repo <org>/<repo> --json state --jq .state
gh issue close <issue-number> \
  --repo <org>/<repo> \
  --comment "Closed by PR #<pr-number>."
```

**Delete the sub-issue branch** (remote and local). Skip the remote one if GitHub already deleted it:

```bash
git checkout main && git pull --ff-only
git push origin --delete <branch-name>
git branch -d <branch-name>
```

If the PR was squash-merged, `git branch -d` refuses because the commits differ. Confirm the PR shows as merged and that the local branch has nothing unpushed, then use `-D`.

**Say what's next.** If the merge releases to production (`sdd.md` → **Preview and release**), remind the dev to check the release went out. If sub-issues remain, name the ones this merge unblocks and ask: *"Ready to move on to the next one?"* If it was the last, tell the dev the whole feature is in `main` and offer to set the overview's Status to `complete` and close it.
