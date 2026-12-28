---
name: spec-planning-learning
description: "Spec a feature for someone else to design. The spec states outcomes and is incomplete on purpose; the dev finds what's missing, designs it, and gets the design approved before code. Use for \"learning spec\", \"learning mode\", \"spec this for an intern/junior\", \"spec it but leave the implementation to the dev\", \"make this program a learning spec\"."
---

# Learning-Mode Spec Planning

> **Project values live in `sdd.md`.** Read it before anything else. It gives the values for the project tokens below (`<org>/<repo>`, `<role-a>`, `<dev-server-command>` and so on); substitute them as you go. Every other `<token>` is a per-run value (an issue number, a branch name).
> - **No `sdd.md`?** This repo isn't set up. Say so, offer `/sdd:init`, and stop.
> - **Workflow adjustments:** that section holds this repo's own changes to the workflow. Where one names this skill or conflicts with it, the adjustment wins.
> - **Companion repos: `none`?** Skip everything here about cross-repo features and twins.
> - **Roles:** `<role-a>` / `<role-b>` stand for whatever roles that file lists, whether that's none, one or five.
> - **Default branch isn't `main`?** Read `main` below as the branch that file names.
> - **Sent here by another sdd skill for one section?** Use that section and go back. Don't enter this mode.

## Entry Trigger

Load this file when the dev wants to spec a feature **for someone else to design**. Triggers include:
- "let's make a learning spec" / "learning mode"
- "make this overview / program a learning spec"
- "spec this out for an intern / for a junior"
- "spec this but leave the implementation to the dev"
- "I want them to figure out the design"

Acknowledge entry with: **"Learning-mode spec planning active."** Then move to Phase 1.

> **If the dev asks for spec planning without naming a mode, ask which one — once:**
>
> "Two modes: **implementation-ready** (zero ambiguity, the spec owns the design — `sdd:spec-planning`) or **learning** (the spec owns the outcomes, the dev owns the design and finds what's missing, with a design-review gate before code). Which one?"
>
> Default to implementation-ready if they don't care. Don't ask twice, and don't switch modes mid-session without saying so.

---

## Why this mode exists

`sdd:spec-planning` exists to eliminate ambiguity so the implementer never has to decide anything. That is the right contract when the goal is a correct build.

It is the wrong contract when the goal is a dev who **grows**. Hand a junior a zero-ambiguity spec and they transcribe it. Hand them a list of design questions and they answer the list: the hard part, noticing what needs deciding, was already done for them.

So a learning spec states the outcomes, says roughly how the system should work, and stops. The dev fills in everything else, down to the code: which functions, where they live, the data schemas, the networking, the failures, and whatever else they realise the feature needs.

> **The line: the spec says what must be true and roughly how the system behaves. It never says what the dev has to figure out.**

Two rules carry the mode:

1. **The spec is openly incomplete.** Every learning issue says so, in one standard banner. The dev knows that gaps are theirs to find. They are not told what the gaps are.
2. **Nothing gets built until the design is approved.** The gate (Phase 4) is where a missed gap surfaces, while it's still cheap.

---

## What goes in, what stays out

**Too specific (implementation-ready mode):**

> Create a `chat_sessions` table with `id`, `companyId`, `userId`, `createdAt`, and a `chat_messages` table indexed on `(sessionId, createdAt)`.

**A question list (does the noticing for them):**

> Decide: how history is stored and queried; how concurrent writes are handled; how streaming reaches the client.

**A learning spec:**

> - R1. A user can pick up their conversation where they left off, on any device.
> - R2. A company's conversations are visible only to that company, and can be deleted on request.
>
> **How it should work:** the chatbot runs in the browser today and forgets everything on reload. It should run on the server and remember. The user sends a message, sees the reply appear as it's written, and the conversation is there next time.

Nothing there mentions two tabs open at once, a reply that dies halfway, or what happens at a million messages. A good proposal raises all three. If it doesn't, the mentor does at the gate.

**The test for any detail you're about to write:** *could the dev find this in the codebase, or reason their way to it from the outcome?*

- **Yes** → leave it out, and add it to the mentor's review notes (below).
- **No, and a wrong guess is costly** → state it. That covers:
  - who may see and do what, in plain words (not how it's checked)
  - product and policy calls that are already made
  - scope and non-goals
  - legal, compliance and retention obligations
  - contracts something outside this feature already depends on
  - hard external limits: a deadline, a vendor, a budget
  - how work ships here: every piece merges to `main` on its own and has to be safe there by itself. State the rule. How the design meets it is the dev's to work out
- **No, but it can be settled at review** → leave it out. A good proposal names it as an assumption, and the mentor confirms or corrects it at the gate.

Never leave a trap. If a spec is silent on something from the "state it" list, that's a mistake in the spec, not a lesson.

### The mentor's review notes

As you leave things out, keep a running list of them in the scratchpad draft. This is what the mentor checks the proposal against.

**It never goes on GitHub**, not in the body, a comment, or a linked issue: the dev reads all of those, and the list is the answer key. Give it to the mentor in chat at handover (Phase 6), and tell them to save it somewhere private, because the scratchpad doesn't outlive the session.

---

## Phase 1 — Intake

Ask everything `sdd:spec-planning` Phase 1 asks — rough description, decisions already locked, constraints, which repos it touches — plus:

1. **Who is building this, and what do you want them to learn from it?** This sets how much "How It Should Work" gives away. Someone on their first feature needs more of the picture than someone on their fifth.
2. **One issue or a program?**
   - **Single issue** — one dev, one PR. The proposal is the design.
   - **Program** — an overview issue too big for one PR. The proposal is the design *and* how the dev wants to split it into sub-issues.
3. **Is there a deadline?** This mode is slower by construction: a gate, and usually more than one round, because the first proposal rarely finds everything. If the work has to ship this week, use implementation-ready mode and teach on the next one. Say that plainly.

Derive the feature slug from the intended overview issue title, exactly as in implementation-ready mode.

---

## Phase 2 — Requirements Conversation

Same posture as `sdd:spec-planning` Phase 2: **you are not the co-designer.** The mentor owns what goes in the spec. Talk about outcomes and behaviour, one topic at a time:

- What is different for the user, or the business, when this is done?
- How does the system work from the outside: who does what, what happens next, what already exists that this joins up with?
- What has already been decided that the dev couldn't know?
- What is out of scope?

Then walk `sdd:spec-planning`'s design areas **with the mentor only**, asking of each: *"Is there anything here they couldn't work out, that would hurt if they got it wrong?"* A yes goes in the spec. Everything else goes in the review notes. The most productive question for those is:

> "What would you reject if their design came back without it?"

### Requirement quality bar

- **Numbered** — `R1`, `R2`, … The proposal and its review refer to them.
- **High level, about outcomes.** A handful for a single issue. If you're past ten, you're probably specifying the design.
- **Checkable without knowing the design.** "A user can pick up their conversation on another device" is checkable against any schema. "The chatbot is robust" isn't checkable at all.
- **No design leakage.** `Use a join table for reviews` is a design. `An invoice can have several reviews, and each names its reviewer` is a requirement.
- **No hints.** Don't write a requirement whose only purpose is to point at a gap. `Two tabs on one conversation must not corrupt it` gives the concurrency problem away; put it in the review notes.

### Update cadence

Same as implementation-ready mode: capture decisions in a **session-local working draft** in the scratchpad (never under `claude/plans/`, never git-tracked), push to GitHub via `gh` after each batch of big changes. GitHub is authoritative for the spec. Keep the review notes in a separate scratchpad file so they can't get pushed with it.

---

## Phase 3 — Decomposition

**The mentor doesn't decompose. The dev does.** How the work splits is a design decision like any other, so create one issue and stop there:

- **Single issue:** the issue is the whole feature. No sub-issues.
- **Program:** the overview is the learning spec. It has **no sub-issues** when it's handed over. The dev pitches them in the design proposal, and they're created after approval (Phase 4).

If the mentor already knows a piece has to be separate (a different owner, a migration that must be specified fully), it can be its own sub-issue from the start. Name it in the overview so the dev designs around it.

**Features that span repos** follow `sdd:spec-planning` → Features that span repos for where issues live, twins and release order. Tell the dev which repos are involved. The contract between them is the dev's to design, unless something outside this feature already depends on it.

Everything else about GitHub structure is unchanged, and lives in one place: follow `sdd:spec-planning` → **Phase 3** for the 64KB limit and measurement command, labels, sub-issue linking via the database-ID `gh api` call, issue naming, and in-place-edit rules. Do not restate those mechanics here — a second copy drifts.

---

## Phase 4 — The Design Gate

The gate is what separates this mode from "we wrote a vague spec." Without it, the gaps get filled silently inside a branch and surface at code review, where changing a schema is expensive.

**The flow:**

1. Mentor creates the learning spec (this skill).
2. Dev reads it, works out what's missing, and posts a **design proposal** as a comment on the issue. **How they get there is theirs** — there is no skill for this half, and if they want to use AI on it they build their own way of doing that. A design its author can't defend doesn't survive review, whoever wrote it.
3. Mentor reviews the proposal and either approves it or requests changes, in a comment.
4. **Program only:** the approved sub-issues get created (below).
5. Only then does implementation start.

**Markers** — these are what tooling and `sdd:spec-implementation` detect, so they're literal:

| Comment | First line |
|---|---|
| Dev's proposal | `## Design Proposal` |
| Mentor approves | `## Design Approved` |
| Mentor requests changes | `## Design Changes Requested` |

Rules:

- **Approval applies to the newest proposal only.** A new `## Design Proposal` comment after an approval reopens the gate. So a revised proposal is posted **whole**, not as a diff against the last one.
- **The approving comment must be authored by someone other than the proposal's author.** Self-approval is not a gate. The one exception is an issue whose Design Gate section says `**Design proposal by**: Claude, reviewed by @<login>`: Claude writes the proposal, and that person reviews and approves it, even from the same GitHub account. Add the line only when the mentor asks for it. `sdd:spec-implementation` → Step 2.5 has the rules.
- **Amendments belong in the approval comment.** If the mentor approves with changes, those changes are written in the `## Design Approved` comment. That comment plus the proposal is the approved design.
- **The comment thread is the record. Don't mirror it into an issue body** — that's a second copy of the design, and the record of what was originally proposed versus corrected is the most useful artifact this mode produces.

### The bar the proposal has to meet

> **Someone else could build it from the proposal without asking a single question, down to the code.**

The issue states that bar and stops. It doesn't list the areas to cover, and neither do you if the dev asks: point them back at the bar.

### Reviewing a proposal

Three passes:

1. **Is it right?** Every requirement holds, and nobody can see or do what they shouldn't.
2. **Is it complete?** Compare it with the review notes. If those are gone, walk `sdd:spec-planning`'s Phase 2 design areas plus where the code lives, networking, failure, concurrency, volume, rollout and testing. Something that needed deciding and wasn't mentioned is grounds to request changes.
3. **Are its assumptions true?** Confirm or correct every product or policy assumption it makes.

> **Don't reject a design because you'd have done it differently.**

Reject when it **fails a requirement**, **breaks an access boundary**, **is silent on something it needed to decide**, or is **expensive to unwind** — a stored shape, a migration, a contract something else will consume. A choice you'd have made differently but can change later is not grounds: approve, and write the concern into the approval comment.

**Point at a missed gap with a situation, not the answer and not the topic list.** "I have the same conversation open in two tabs and send from both. What happens?" teaches. "Add a version column" hands over the decision, and "you missed concurrency, retries and indexing" hands over the noticing.

### Programs: pitching the sub-issues

A program's proposal carries a `### Sub-Issues` section: the split the dev wants and why. For each sub-issue: a title, what it delivers, its acceptance criteria, what it depends on, how it ships (what's live once it merges, and why `main` is safe if nothing after it lands), and **where its design lives**:

- **This proposal** — the design above already covers it down to the code.
- **Its own proposal** — it goes through its own gate before it's built. This is for slices whose detail can't honestly be settled yet, or when the whole design won't fit in one comment (GitHub caps a comment at 64KB, like a body). The program proposal still settles whatever the slices share: the architecture, the data they have in common, and the contracts between them.

The mentor reviews the split along with the design. The usual reasons to push back: a slice that isn't safe in `main` on its own (`sdd:spec-planning` → **Every sub-issue ships to `main` on its own**), a slice that delivers nothing on its own, the same decision left to two slices, an order that doesn't work, or a requirement no slice delivers.

**After approval, create the sub-issues** from the approved split, with the sub-issue template below. Claude can do this on request, because the thinking is done. Transcribe what was approved, amendments included, and add nothing: if a slice is too thin to write up, that's a gap in the proposal and it goes back to the dev. Then link each one under the overview and fill in the overview's Implementation Order.

A revised program proposal reopens the gate for every sub-issue that points at the overview.

---

## Phase 5 — Issue Creation

Use the templates at the bottom of this file, and the `gh` mechanics from `sdd:spec-planning` → **GitHub Issue Operations**.

Mandatory markers:

- **`**Spec Mode**: learning`** in the header of the overview (or the single issue), next to `**Status**`. `sdd:spec-implementation` and `sdd:full-review` read it to decide how to treat the spec.
- **The learning banner** at the top of every learning issue. It's the only thing telling the dev that the gaps are theirs. Without it, the issue reads as a sloppy spec.
- **`**AI implementation after approval**: permitted | not permitted`** in the Design Gate section. `permitted` means that once the design is approved, the dev can have Claude build it: the learning was the design. `not permitted` means the dev writes the code too, and `sdd:spec-implementation` will refuse to. Ask the mentor which; don't assume.
- **`**Design**: #<n>`** on every sub-issue: the issue whose comments hold its approved design. That's the overview's number, or the sub-issue's own number if it has its own gate.

### Writing acceptance criteria in this mode

Follow `sdd:spec-planning` → **Writing acceptance criteria** — outcome altitude, user-story shape, 3–7 per issue, observable. Two additions:

- **A criterion must be verifiable without knowing which design was chosen.** If confirming it requires knowing the table shape, it's describing the design.
- **A criterion must not give a gap away**, for the same reason a requirement mustn't.

On a program the mentor writes the overview's criteria, for the feature as a whole. The dev pitches each sub-issue's.

---

## Phase 6 — Final Review

### The mechanical check

- [ ] `**Spec Mode**: learning` is in the header, and the banner is at the top
- [ ] Every requirement is numbered, outcome-level, and checkable without knowing the design
- [ ] Nothing in the issue lists questions, decisions or areas for the dev to cover
- [ ] Everything on the "state it" list is stated: access rules in plain words, policy calls, scope, compliance, outside contracts, hard limits, and that every piece ships to `main` on its own
- [ ] No design has leaked in: no tables, functions, endpoints or file paths, unless they already exist and are a stated limit
- [ ] The Design Gate section is present, with the AI-implementation field set
- [ ] Acceptance criteria are 3–7 outcome-level rows
- [ ] Program: no sub-issues beyond any the mentor deliberately fixed, and the gate section asks for the split
- [ ] The review notes are not on GitHub

Fix anything failing here before you hand the spec over.

### Read it once as the dev

Read the issue start to finish with none of this conversation in your head, and ask two things:

- **Do I know what I'm trying to achieve, and when I'd be done?** If not, it's vague rather than ambiguous. The approach should be open. The goal shouldn't be.
- **Is there anything I'd get wrong that I had no way of knowing?** If so, state it.

### Then hand it over

Give the mentor the review notes in chat, then confirm:

> "Learning spec is finalized. The dev's next step is a design proposal on #N. Above is what I left out on purpose, for you to check their proposal against. Save it somewhere they won't see it, because it isn't on GitHub and won't outlive this session."

---

## Learning Issue Template

Used for the overview of a program, and for a single-issue feature.

```markdown
> **Learning-mode spec.** This spec is incomplete on purpose. It tells you what has to be
> true and roughly how it should work. Everything it doesn't say is yours to notice and
> decide. Post a `## Design Proposal` comment and get it approved before writing code.

# <Feature Name>

**Status**: planning | ready | in progress | complete
**Spec Mode**: learning
**Date Started**: YYYY-MM-DD

---

## Background

<Why this is being built, what problem it solves, who asked for it.>

## Goals

- ...

## Non-Goals

- ...

## Requirements

- R1. ...
- R2. ...

## How It Should Work

<A few paragraphs on the system from the outside: who does what, what happens next, what
already exists that this joins up with. Describe behaviour, not construction.>

## Constraints

<Only what the dev couldn't find out alone: access rules in plain words, policy calls already
made, compliance, outside contracts, hard limits.>

- Every piece of this merges to `main` on its own, and has to be safe there even if nothing after
  it lands. There is no shared branch to collect unfinished work on.
- ...

## Acceptance Criteria

<3–7 outcome-level rows, verifiable without knowing the chosen design.>

- [ ] ...

---

## Design Gate

Implementation does not start until a design proposal on this issue is approved.

1. Post your design as a comment starting `## Design Proposal`. The bar: someone else could
   build it from your proposal without asking you a single question, down to the code.
2. Give your reasons, what you considered and rejected, and every assumption you made.
3. <Program only> Include a `### Sub-Issues` section: how you want to split the work and why.
   For each one: title, what it delivers, acceptance criteria, what it depends on, what's live
   once it merges and why `main` is safe if nothing after it lands, and whether its design is
   covered here or needs its own proposal.
4. Wait for a `## Design Approved` comment before writing code. If you revise, post the whole
   proposal again.

**AI implementation after approval**: permitted | not permitted

---

<!-- Program only. Left empty at handover; filled in from the approved proposal. -->

## Implementation Order

| # | Sub-Issue | GitHub | Design | Depends On | Can Parallel With | Live After Merge |
|---|-----------|--------|--------|------------|-------------------|------------------|
```

---

## Sub-Issue Template (program, after approval)

For a sub-issue whose design is covered by the program proposal:

```markdown
> **Learning-mode spec.** The design is the approved proposal on #<overview>, not this issue.

**Design**: #<overview>

## Description

<What this slice delivers, from the approved split. Name the parts of the proposal it builds.
Link to them, don't copy them.>

**Requirements covered**: R1, R3 (from #<overview>)
**Live after this merges**: <from the approved split>

## Acceptance Criteria

- [ ] ...

**AI implementation after approval**: permitted | not permitted
```

For a sub-issue with its own gate:

```markdown
> **Learning-mode spec.** This spec is incomplete on purpose. Everything it doesn't say, and
> the approved proposal on #<overview> doesn't settle, is yours to notice and decide. Post a
> `## Design Proposal` comment here and get it approved before writing code.

**Design**: #<this issue>

## Description

<What this slice delivers, from the approved split.>

**Requirements covered**: R2 (from #<overview>)
**Live after this merges**: <from the approved split>

## Acceptance Criteria

- [ ] ...

## Design Gate

Post a `## Design Proposal` comment on this issue and wait for `## Design Approved` before
writing code. Same bar as the program proposal. It has to fit the approved design on #<overview>.

**AI implementation after approval**: permitted | not permitted
```

The number in `**Design**: #<this issue>` only exists after creation, so set it with a quick `gh issue edit` afterwards. On cross-repo sub-issues write the reference in full (`owner/repo#n`).
