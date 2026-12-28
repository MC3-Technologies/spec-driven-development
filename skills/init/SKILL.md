---
name: init
description: "Set up spec-driven development in a repo - research the project, write sdd.md, add the CLAUDE.md sections, and enable the plugin for the team. Also migrates a repo that has the older copied-in claude/skills toolkit. Use for \"/sdd:init\", \"set up SDD here\", \"bootstrap the spec workflow\"."
---

# Set Up SDD in This Repo

The workflow itself lives in this plugin. The repo gets only what is specific to it:

| File | Holds |
|---|---|
| `sdd.md` | Project values, workflow adjustments, conventions, security context, design system |
| `CLAUDE.md` | Verification commands and git rules, which apply outside the workflow too |
| `.claude/settings.json` | The entry that declares this plugin for everyone on the repo |

Never copy the plugin's skills or agents into the repo. A copy stops updating and drifts.

**If `sdd.md` already exists**, the repo is set up. Say so, offer `/sdd:sync`, and continue only if the dev wants to redo a section.

---

## Step 1 - Check the ground

```bash
git rev-parse --show-toplevel
gh auth status
gh repo view --json nameWithOwner,defaultBranchRef,hasIssuesEnabled
ls claude/skills/spec-implementation.md .claude/agents/ 2>/dev/null
```

- **Not a git repo, or no GitHub remote:** stop. Specs are GitHub issues, so the workflow needs one. Offer to help create it.
- **`gh` missing or signed out:** ask the dev to install it from https://cli.github.com or run `! gh auth login`, then continue.
- **Issues disabled:** tell the dev. Nothing works until they're on.
- **`claude/skills/spec-implementation.md` exists:** the repo has the older copied-in toolkit. Do **Migrating from the copied-in toolkit** below in place of Steps 2 and 3.

## Step 2 - Learn the project

Read the README, the manifest and lockfiles, the CI workflows and the directory layout. Fill the **Project**, **Roles** and **Preview and release** values from what you find. For the last, read the deploy workflow itself: what starts a preview, what database it gets, and what a push to the default branch does.

Conventions, security context and design system need real reading. On a codebase of any size, dispatch three read-only `general-purpose` agents in one message, one per section, each told to:

- cover the points listed in that section's comment in `${CLAUDE_SKILL_DIR}/sdd-template.md`
- cite a real file path for every point
- where the code is inconsistent, say so and name the dominant pattern
- say plainly when something doesn't exist ("there is no design system"), not assemble one from scraps
- report how things are built, not vulnerabilities or improvements

On a small or empty repo, read it yourself. **For a brand-new project there is nothing to infer:** ask the dev for the intended stack and roles, and write "not decided yet" for the rest.

Spot-check the claims before you keep them. These sections define "correct" for every later review, so one wrong convention means false findings on every PR.

Then ask the dev, in one message, only for what the code couldn't tell you. Always include: **do features here often need changes in another repo too?**

## Step 3 - Write `sdd.md`

Copy `${CLAUDE_SKILL_DIR}/sdd-template.md` to `sdd.md` and fill it in. Keep every heading, because the skills and `/sdd:sync` look sections up by name. Write `none` where something doesn't apply; don't leave a blank. Replace each comment with content.

No secrets in this file: it's committed. In a public repo, show the dev the **Security context** section and get their okay before it goes in.

## Step 4 - Update `CLAUDE.md`

Find the project's real typecheck, lint, build, test and dev-server commands and run each once, except the dev server. If one doesn't exist, say so in the table. Don't invent one.

Create `CLAUDE.md` if it's missing. Otherwise add these sections and leave everything already there alone, merging with an equivalent section if there is one:

```markdown
## Spec-driven development

Features are planned as GitHub issues and built from them with the `sdd` plugin. Project values are in `sdd.md`. If the `sdd:` skills aren't available, run `claude plugin install sdd --marketplace MC3-Technologies/spec-driven-development` once per machine, then `/reload-plugins` (source: https://github.com/MC3-Technologies/spec-driven-development).

## Verification Commands

Claude runs these to check its own work. Anything visible in a browser is checked by the dev, unless they okay Playwright.

| | Command |
|---|---|
| Typecheck | `...` |
| Lint | `...` |
| Build | `...` |
| Tests | `...` |
| Dev server | `...` at `<url>` |

## Git & Attribution

- Claude does not commit or push unless the dev explicitly grants it, for a stated action and scope. The default is no.
- Claude never merges. Every PR goes to the default branch, and a person merges it.
- Commits and PR bodies never carry an AI signature: no `Co-Authored-By: Claude` trailer and no "Generated with Claude Code" line.
```

**With companion repos**, also record the contract commands. If this repo provides the contract: how to regenerate the spec file, how to check it against the code, and how to call the API locally without the companion app. If it consumes one: where the copied spec lives, how to regenerate what's derived from it, and the local mock that serves it. List anything missing for the dev; don't invent it.

## Step 5 - Enable it for the team

From the repo root:

```bash
claude plugin marketplace add MC3-Technologies/spec-driven-development --scope project
claude plugin install sdd@spec-driven-development --scope project
```

This records the plugin in `.claude/settings.json`, so it's declared for everyone who trusts the folder. Each teammate still installs it once on their own machine, with the one-line command in `CLAUDE.md` (Step 4). That covers every repo they have. If the dev only wants it for themselves, skip this step.

Offer auto-update, and leave it off unless they want it: `"autoUpdate": true` on the `spec-driven-development` entry under `extraKnownMarketplaces` in that file. It means each push to the workflow reaches the team without anyone reviewing it first.

Then make sure the settings file can be committed:

```bash
git check-ignore .claude/settings.json
```

No output is what you want. If it prints the path, un-ignore it:

```gitignore
.claude/*
!.claude/settings.json
```

It must be `.claude/*`, not `.claude/`: git doesn't look inside an excluded directory, so exceptions below one never apply. Keep any exceptions already there.

## Step 6 - Confirm

Run `git status --short`, then give the dev a short summary: the files written, anything marked "not decided yet" or missing, and anything the research was unsure of. Ask what you got wrong. Leave the commit to them unless they've granted it.

End with what to do next: *"Say 'let's plan a feature' to write your first spec. Run `/sdd:sync` to pick up workflow changes."*

---

## Migrating from the copied-in toolkit

Older installs copied the workflow into `claude/skills/` and `.claude/agents/` and pasted project values into each file. Move those values out, then remove the copies.

1. **Collect the values.** They've already been researched and reviewed, so carry them over as written:

   | From | To, in `sdd.md` |
   |---|---|
   | `.claude/agents/code-reviewer.md` → Project Conventions, and any rewritten language or framework checklists | Conventions |
   | `.claude/agents/security-reviewer.md` → Project-specific context | Security context |
   | `claude/skills/frontend-design.md` → Design System Constraints, and changed breakpoints | Design system |
   | Repo, roles, routes, dev server and companion repos, as filled in across the skills | Project, Roles, Companion repos |
   | Not in the old toolkit: research it as Step 2 says | Preview and release |

2. **Look for local rules.** Compare each old file with this plugin's version (`${CLAUDE_SKILL_DIR}/../<name>/SKILL.md`, `${CLAUDE_SKILL_DIR}/../../agents/<name>.md`). Some differences are filled-in values, or an older copy of the workflow. Anything else is a rule this team added. Show those to the dev one at a time: it goes into `sdd.md` (under **Workflow adjustments** if it changes how a skill or agent works), into `CLAUDE.md`, it's proposed upstream, or it's dropped. Never drop one silently.
3. **Write `sdd.md`** (Step 3), then check that paths and claims carried over still hold.
4. **Remove the old copies, after the dev says yes** to the exact list, and only once `sdd.md` is on disk: read it back first, and never put the write and the removal in the same batch. If the write failed, stop here. The old skills, `claude/README.md` and `claude/workflow.svg` go, and from `.claude/agents/` only `spec-implementation-validator.md`, `code-reviewer.md`, `security-reviewer.md` and `spec-impact-analyst.md`. Leave other agents and `claude/plans/` alone. If any of these files has uncommitted changes, stop and ask first, because git can't bring those back. Use `git rm`, then list both folders to confirm they're gone. Claude Code protects `.claude/`, so if a removal there is refused, give the dev the exact `git rm` command to run and say the migration isn't finished until they do.
5. **Clean up `CLAUDE.md`.** Remove the `## Context Files` entries that load `claude/skills/*`, and `## A Note on Agents`. Keep entries for skills that aren't part of this workflow. Then do Steps 4 to 6.
