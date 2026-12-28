# Why the workflow works this way

The reasoning behind the skills and agents, including what was tried and removed. You don't need it to use
the workflow. Read it before changing the workflow.

## Two spec modes

The default mode removes ambiguity so the implementer never has to decide anything. That's the right
contract when the goal is a correct build. It's the wrong one when the goal is a dev who **grows** —
hand a junior a zero-ambiguity spec and they transcribe it, learn nothing, and an AI would have
transcribed it faster. The spec already did the part worth doing.

| | Implementation-ready (`sdd:spec-planning`) | Learning (`sdd:spec-planning-learning`) |
|---|---|---|
| Spec owns | Requirements **and** the design | High-level outcomes, and roughly how the system should work |
| Dev owns | Building it | **Finding what's missing and designing all of it**, reviewed before code |
| Body sections | Data Model / Service / Frontend / Auth / Edge Cases | Requirements (`R1`…) / How It Should Work / Constraints |
| Who splits the work | The spec | The dev, in the design proposal |
| Gate before code | The planning checklist is clean | An approved design proposal |
| Marker | `**Spec Mode**: implementation-ready` | `**Spec Mode**: learning` + a banner on every learning issue |

### A learning spec is incomplete on purpose

It says what has to be true and roughly how the system behaves, then stops. The dev fills in the rest,
down to the code: functions and where they live, data schemas, networking, failure, whatever else they
realise it needs. The issue gives them a bar, not a list: *someone else could build it from your
proposal without asking a single question.*

An earlier version listed every open decision in a `## Decisions You Own` table. That made the dev
answer the list, when noticing what needs deciding is the harder skill and the one worth teaching. The
table is gone, and two things replace what it did:

- **The banner says the gaps are deliberate.** The dev knows that finding them is the job, so silence
  can't be mistaken for "already decided".
- **The mentor gets the list instead.** Planning produces private review notes of everything left out,
  handed over in chat and never put on GitHub. They're what the proposal is checked against.

Some things are still stated, because the dev couldn't find them out and a wrong guess is costly: who
may see and do what, policy calls already made, scope, compliance, contracts something else depends on,
and hard limits. Leaving one of those out isn't a lesson, it's a trap.

### A whole program can be a learning spec

Put the mode on an overview issue and the dev designs the program, **including how it splits into
sub-issues**. The overview is handed over with none. The proposal pitches them, the mentor reviews the
split with the design, and they're created after approval. Each one's `**Design**: #<n>` line says where
its approved design lives: on the overview if the program proposal covers it down to the code, or on
itself if it needs a proposal of its own.

### The design gate is what makes it a mode rather than a vague spec

Dev posts a `## Design Proposal` comment → mentor posts `## Design Approved` (or
`## Design Changes Requested`) → implementation starts. The markers, the rules and the bar for
approving live in `sdd:spec-planning-learning` → *Phase 4 — The Design Gate*.

- **Approval applies to the newest proposal only**, and can't be self-approved. A new revision reopens
  the gate.
- **Amendments live in the approval comment.** The approved design is the proposal plus that comment,
  and the thread stays the record — it's never copied into the issue body. Two copies of a design is
  the same trap as two copies of a spec, and the history of what got corrected is the useful part.
- `sdd:spec-implementation` **checks the gate before reading any code** (Step 2.5) and refuses to build
  without an approval. It builds the *approved* design, flagging disagreement rather than silently improving
  it — substituting a better schema erases both the decision and the reason for it.
- The gate carries `**AI implementation after approval**: permitted | not permitted`. Set it to
  `not permitted` when the dev should write the code too; the implementation skill then stops after
  branch setup and offers review instead.

### There is no skill for the dev's half of this

This workflow used to ship one — `design-proposal.md`, which walked the open decisions with the dev
under a hard rule that Claude never made them. It's gone. A skill whose whole job is *not* to answer
the question it's being asked is a thin thing to hold a mode together, and the honour system it ran on
was already the real mechanism: nothing ever stopped someone opening a fresh session and asking for the
whole design.

So the dev's half is now unsupported on purpose. **How they reach a design is theirs to work out** — if
they want AI in that loop, they build their own way of doing it, which is itself a thing worth having
learned. `sdd:spec-implementation` still refuses to write the proposal for them, because that path runs
through this workflow and skipping the gate with extra steps is not something it should offer.

What holds the mode together was never the skill: a clear outcome, a mentor who knows what was left
out, and a review before code. A design its author can't explain doesn't survive the gate, whoever
wrote it.

**The cost, honestly.** Expect more than one round at the gate, because a first proposal rarely finds
everything. And the review now carries more weight: a gap that both the dev and the mentor miss isn't
written down anywhere, and surfaces in the build.

---

## Agent orchestration

Work is split across two file types, divided by **what needs a human**:

| | Agents (`agents/`) | Orchestrator skills (`skills/`) |
|---|---|---|
| Does | Reads specs, diffs, code. Produces findings. | Triage, every edit, every question to the dev, the validation handoff. |
| Tools | `Read, Grep, Glob, Bash` — no `Edit`, no `Write` | everything |
| Owns | **what** gets checked and the output contract | **how** the workflow runs end to end |

This split isn't stylistic. A subagent has nobody to answer it, so anything requiring the dev — "sign
in as an admin and confirm" — can't live in an agent. And parallel agents editing one working tree
corrupt each other's changes, so the write tools come off. Each agent returns a fixed output block,
which is what lets a skill merge several reports into one table mechanically.

### Why an agent, and why usually not

**Fresh context is an asset.** A session that just wrote something is the worst reviewer of it. All
four remaining agents exist for this reason and no other: each starts blank and can't rubber-stamp
work it remembers doing.

That is now the *only* reason. There used to be a second — **context is a cost** — which is what
`implementation-scout` was for: it read half the codebase so the implementing session didn't have to,
and handed back a page. The trade doesn't hold on recon. The paths and patterns a scout finds are
exactly the ones the implementer needs *open*, and a page of claims has to be re-verified path by path
before you can rely on any of it — at which point you've read the files anyway. Recon is inline now
(`sdd:spec-implementation`, Step 5), and the rule generalises: **delegate reading you won't need again;
do the reading you're about to build on.**

Anything conversational fails both tests. Planning's design conversation stays in the main session,
one decision at a time, with you.

### Consequences worth internalising

- **Criteria live in exactly one place.** Changing what the code reviewer checks means editing
  `sdd:code-reviewer`. Skills deliberately don't restate criteria — a second copy drifts out of sync
  and you won't notice which one is stale.
- **Agent output is claims, not facts.** Every orchestrator has a triage step that re-checks findings
  against the real file before you see them, and reports how many it dropped.
- **Skills are the entry point, always.** Dispatching an agent directly gets you a parsed contract
  with no triage and no path to a fix.

### Gaps get found in the build, not before it

There used to be a fifth skill between planning and implementation: `spec-gap-assessment.md`, four
auditor agents reading a finalized spec cold and reporting the decisions an implementer couldn't make
alone. It's gone, and the auditors with it.

Not because it found nothing — because of *when* it found it. Every gap worth having got resolved
twice: once in the abstract at the end of planning, from the issue text, and again for real during
implementation, when the codebase turned out to have an opinion. The second pass is the one that
produced the answer, because that's where the constraint actually lives. The first was a table the dev
worked through on the way to it.

So the gate moved into the build:

- `sdd:spec-implementation` **Step 5** reads the codebase against the spec before any code is written
  and surfaces spec-vs-reality discrepancies then — a blocker goes to the dev with nothing yet
  committed.
- **Step 6's rules** stop and ask rather than improvising when the spec doesn't say.
- Planning keeps its **mechanical checklist** — structural facts, no judgement — plus the one gap a
  checklist can't catch: **a decision the planning conversation actually made and never wrote down.**
  That one is real, it is invisible to everyone who was in the room, and finding it never needed an
  agent. A detail nobody decided, because nobody needed to, is not a gap; that one belongs to the
  implementer.

**What was lost, honestly.** The assessment's bar was *reversibility, not completeness* — a gap
counted only when guessing wrong was expensive to unwind: a stored shape, a consumed contract, an auth
boundary, a policy call that wasn't the dev's. That was a good axis and it is now unenforced at
planning time. It survives where it does the most work, as the design gate's bar for approving
(`sdd:spec-planning-learning`, Phase 4): reject a design for a failed requirement, a broken boundary, a missed
decision, or something expensive to unwind — never for a choice you'd have made differently but could change later.

Two smaller things the same removal took with it: the *defaults* mechanism, where an auditor proposed
the reasonable answer and the dev vetoed rather than approved, and the drop-count health signal from
triage. Both were solving for the volume the assessment itself produced.

### The review is pitched at the product

Acceptance criteria are written at outcome altitude (see below); the review is measured the same way.
`code-reviewer` used to sort findings into `BUG` / `CONVENTION` / `TYPESCRIPT` / `QUALITY` behind three
gates, the last of which asked only that a consequence be *named*. "Fragile", "unclear", "would be
cleaner" cleared that often enough that a review of a perfectly working diff routinely handed the dev
eight rows about shape — and **a review that gets skimmed is where the missing ownership check
survives.**

So the category enum is now the bar:

| Category | Reports |
|---|---|
| `BEHAVIOUR` | a user gets or sees the wrong thing |
| `DATA` | persistent state ends up wrong, lost, or readable by the wrong person |
| `GUARD` | a server-side boundary — authorization, tenancy, ownership, input validation — is missing or wrong |
| `SCALE` | correct on today's data, breaks at real volume |
| `CONVENTION` | a documented project convention, with the cost named |

A finding that fits none of them isn't one: mechanical fix → `CLEANUPS`, otherwise dropped.
Maintainability, naming and idiom didn't stop mattering — they stopped being what this review is for.

**The escape hatch is three categories wide, and that's deliberate.** `GUARD`, `DATA` and `SCALE` are
reportable with **no user-visible symptom today** — a missing server-side guard on a route nobody has
abused yet is precisely the big thing a product-focused review must not lose, and it is invisible to
any symptom test. What bounds the exemption is the enum plus a requirement to name the concrete path:
the route, the role, the id, the table, the growth curve. *"No server guard on `updateProject`; a
member can PATCH another org's by id"* passes. *"Authorization should be more centralised"* does not.
`BEHAVIOUR` and `CONVENTION` get no exemption.

`sdd:full-review`'s triage step 5 enforces the same bar on the way to the table, and explicitly forbids
dropping a `GUARD` row because nothing has gone wrong yet.

The other two reviewers are tuned separately, and on purpose:

| Agent | Treatment | Why |
|---|---|---|
| `security-reviewer` | **Deliberately uncapped**, `INFO` removed | A missed vulnerability costs incomparably more than an extra row. The mandatory attack path already does the filtering a cap would, without the downside. `sdd:full-review`'s triage explicitly exempts security rows from the "is this worth the dev's time" pass. |
| `spec-implementation-validator` | **Unchanged** | Structurally immune — one row per acceptance criterion, in spec order, no merging or skipping. Row count is bound by the spec, not by the agent's appetite. Its failure mode is the opposite one: over-claiming `Met`, which the evidence requirement guards. |

`code-reviewer` and `security-reviewer` will now overlap on some `GUARD` rows — one from the product
side, one from the attack side. That's intended; triage merges duplicates. Staying quiet about a
missing check because the other agent might catch it is how it gets missed.

The unifying idea is not "report less." It's that **the agent should do the sorting the dev would
otherwise do by hand** — which is why the code review's two buckets map exactly onto the
batch-fix / one-by-one split the resolution flow already had.

---

### Every sub-issue ships to `main`

Sub-issues used to merge into an overview branch, which collected the whole feature. Two things were
wrong with that. The feature reached production as one large, late release, and the workflow never said how that
branch got to `main` or who reviewed it as a whole.

Now each sub-issue branches from `main`, is checked on its own preview, and merges to `main`. The
overview is only an issue: the plan and the tracker.

**This moves the hard part into planning.** An overview branch forgave a bad split, because nothing was
live until the end. Now every merge may be a release, so planning asks of each sub-issue: *if we merged
this one and stopped, would production be fine?* The answer is written in its **Shipping to main**
section, and Implementation Order lists what's live after each merge, so the whole path can be read
before anything is built. The code reviewer checks the same thing on the diff.

- **Hiding unfinished work is simplest-first.** Usually the link or route ships last. Flags are for
  when that can't work, because each one is a second version of the product until someone removes it.
- **The dev validates after the PR opens, not before,** because the preview needs the PR. It's closer to
  production than a laptop, and it's the exact commit that will merge.
- **Claude never merges.** It used to be able to, with a grant, when the target was an overview branch.
  With every PR going to `main`, a person decides each release.

**The cost, honestly.** Dependent sub-issues wait for each other's merge, so a long chain is slow and
reviews have to be prompt. Changing something already in use takes more sub-issues: add, move over,
remove. A repo with no previews has to name what stands in for them.

### Implementation is test-first by default

Outcome-level criteria change what TDD is worth. A criterion is a statement about what the product
does, so a test written from one tests the thing the sub-issue exists for — and the spec's edge cases
(on a learning spec, the approved design's failure handling) are already a list of cases somebody sat
down and wrote out.

`sdd:spec-implementation` Step 6 defaults to test-first for service and API methods, logic and data
transforms, **guards** (the negative case is the test, and it's the one nobody writes afterwards), the
spec's stated edge cases, and any bug found on the way. It doesn't for visual and layout work, thin
wiring with no logic of its own, migrations, or an area with no harness for that kind of test.

**Claude makes that call and keeps building.** It is not a gate and it doesn't stop to ask permission
— when it skips test-first on something that looks like it should have had one, it says so in a line
and carries on. The dev can push back. A question that pauses the build to negotiate a testing
approach costs more than the answer is worth.

One knock-on for the handoff below: a criterion with a passing test behind it still goes on the dev's
browser list if it's user-visible — the test proves the logic, not the product — but the handoff cites
the test, so the dev knows which half is already pinned down.

### Validation is manual, on purpose

Earlier versions drove Playwright: navigate the route, screenshot it, resize to three breakpoints,
re-run the exploit. It worked, and it was **wildly** expensive — a single acceptance-criteria loop
could eat more context than the implementation it was checking, for a question the dev answers in
seconds on a screen they already have open.

So the browser came out by default. Every skill that used to validate visually now splits the work, with the dev's half done on the PR's preview:

| Claude verifies | The dev verifies |
|---|---|
| Typecheck, lint, build, tests | Anything visible in a running app |
| Each criterion has an unbroken code path, entry point → data → user | That the outcome actually holds |
| Nothing outside the sub-issue's scope was touched | Repro recipes, code and security alike |

What Claude owes the dev in exchange is a **handoff worth following**. Both review agents ship a
step-by-step repro recipe with *every* finding — setup, the role to sign in as, numbered steps, and
both outcomes spelled out: *"1. Grab an invoice id from another org. 2. Open `/invoices/<that-id>`.
Vulnerable: it loads. Safe: 403."* The orchestrator groups them by auth role so the dev signs in once
per role, leads with the checks that need no sign-in at all (`curl`, a DB query), and never asks for a
check whose two outcomes look the same. A finding the dev can't run is a finding they have to take on
trust, and static analysis is wrong often enough that trust is the wrong thing to ask for.

Where no recipe can settle it — IAM scope, a hardcoded secret, a `SCALE` row needing 100k rows — the
finding says so explicitly rather than shipping a check that would pass either way.

Two consequences to be aware of:

- **Findings can stay `Unverified` forever.** If the dev doesn't run the recipe, the finding
  is reported as unverified rather than quietly dropped or promoted. Unverified is not false.
- **Fix loops are 3 rounds of fix-and-hand-back**, not 3 rounds of retry-in-a-browser. On the fourth,
  Claude stops and asks for the runtime evidence it can't see — console output, network response.

**Playwright is opt-in, per dev say-so.** If the dev explicitly okays it ("use Playwright for this"),
the main session may run the handoff or repro recipes itself through the Playwright MCP tools. The
grant is scoped to what the dev said, it uses only the test accounts the dev provides, and it prefers
snapshots to screenshots. A Playwright pass is evidence, not sign-off. The review agents never
drive a browser. Claude never offers it unprompted. Rules: *Browser validation (dev opt-in)* in
`sdd:spec-implementation`.

### Full-run mode: branch to open PR, unattended

Tell Claude to **"go fully through"** on a spec implementation and it takes each selected sub-issue
all the way to an open PR without stopping at the usual checkpoints. For each sub-issue it makes the
branch, implements the issue, self-checks, commits, pushes, opens the PR with its preview, then
validates every acceptance criterion on that preview through the Playwright MCP tools. It asks
everything it needs up front (sub-issues, test accounts per role) and then runs.

The request is itself the grant. It covers commit, push, PR and Playwright for the selected
sub-issues and nothing else: **it never merges**, and the PR review is where the dev signs off. It
still hard-stops on a failed learning-mode design gate, spec ambiguity, branch conflicts, a criterion
that fails 3 fix rounds, or a sub-issue that depends on an unmerged one. Criteria Playwright can't
settle land in the PR's `## Validation` section as manual checks. Details: *Full-Run Mode* in
`sdd:spec-implementation`.

### Git: default no, never signed

Claude creates branches, opens PRs and cleans up merged branches. It does **not commit or
push** unless the dev explicitly grants it, naming the action ("commit and push") and the scope (this
sub-issue, or the whole feature). Permission to commit isn't permission to push, grants don't carry
across sessions, and Claude never asks for them. **It never merges**, and there's no grant for it. Even
with a grant it won't force-push, push to `main`, or use `--admin`.

Commits and PR bodies **never carry an AI signature**: no `Co-Authored-By: Claude` trailer, no
"Generated with Claude Code" footer. The skills and the `CLAUDE.md` section `/sdd:init` writes both
say so. To enforce it at the harness level as well, set this in `.claude/settings.json` or your
user settings:

```json
{ "attribution": { "commit": "", "pr": "" } }
```

### Acceptance criteria are outcomes, not tasks

The other failure this workflow has been tuned against: criteria that drift down into implementation
detail — one checkbox per field, per prop, per handler. Every row ticks, the validator reports
`8 of 8 met`, and the thing the sub-issue was supposed to build doesn't work. Granular criteria
describe the parts; nobody ever checked the whole.

So criteria are written at **outcome altitude**, in user-story shape where there's a user:
*"a `<role-a>` can filter the invoice list by status and see only matching rows."* 3–7 per
sub-issue. The field names and method signatures still exist — they live in the sub-issue's
**Data Model / Service / Frontend** sections, which is where the implementer reads them anyway.
Restating them as criteria never made them more binding; it just turned the definition of done into
a diff checklist.

This one rule ripples outward, which is why it's worth stating here rather than only in
`sdd:spec-planning`:

- `spec-implementation-validator` no longer matches a criterion to a line. `Met` means the whole
  outcome is delivered end to end, and it cites every layer. Two of three layers present is
  `Partial`, even when each is individually correct.
- `code-reviewer` is pitched at the same altitude. A review that reports on code shape while criteria
  are written about outcomes is measuring a different thing than the definition of done — see *The
  review is pitched at the product* above.
- Criteria are what the test-first pass writes tests from. Outcome criteria produce tests of
  behaviour; task criteria produced tests of the implementation, which is the failure test-first
  exists to avoid.
- The dev's validation handoff is derived straight from the criteria. Outcome criteria produce a
  short list of things to exercise; task criteria produced a list of code to stare at.
