---
name: sync
description: "Update the SDD workflow to the latest version, show what changed, and add anything new it needs to sdd.md. Use for \"/sdd:sync\", \"sync the SDD workflow\", \"update the spec workflow\", \"are we on the latest SDD\"."
---

# Sync the SDD Workflow

The skills and agents live in the plugin, so syncing them is a plugin update. The one file to reconcile is `sdd.md`, and the project's content in it always wins.

If `sdd.md` is missing, the repo isn't set up: offer `/sdd:init` and stop.

## Step 1 - Note the installed version

```bash
claude plugin list --json
```

Find the entries whose `id` starts with `sdd@`. Note `version` (a commit SHA), `scope` and the marketplace name after the `@`. The same plugin can be installed at more than one scope; a `project` entry carries the `projectPath` it belongs to, so ignore other repos' entries.

## Step 2 - Update

```bash
claude plugin marketplace update <marketplace>
claude plugin update sdd@<marketplace> --scope <scope>
```

Run the second command once per scope found. If either fails, report the error and stop. Then list again for the new `version` and `installPath`.

## Step 3 - Say what changed

If the version is the same, say the workflow is up to date, and still do Step 4: a teammate may have updated without reconciling the file.

Otherwise summarise the difference:

```bash
gh api repos/MC3-Technologies/spec-driven-development/compare/<old>...<new> \
  --jq '.commits[].commit.message, .files[].filename'
```

For a fork, use its repo. If the old commit no longer exists upstream, compare the two versions' folders instead. Tell the dev what will **behave differently** for them, not which lines moved.

## Step 4 - Reconcile `sdd.md`

Compare it with `<new installPath>/skills/init/sdd-template.md`, not with the copy this session loaded, which is the old one.

- **A section or table row the template has and the project doesn't:** research the value as `/sdd:init` Step 2 does, ask about what the code can't tell you, and add it.
- **A section the project has and the template doesn't:** leave it, and mention it.
- **Anything already filled in:** never change it, except as the next point allows.
- **A workflow adjustment for something the workflow no longer has** (a rule about overview or feature branches, say): show it to the dev, say what replaced it, and remove it only if they agree. Look in any `sdd/*.md` files it links to as well, and check the `CLAUDE.md` git rules for the same thing.

If nothing is missing or out of date, don't touch the file.

## Step 5 - Finish

Tell the dev:

- To run `/reload-plugins` or restart Claude Code. Until then this session is still using the old version.
- Whether `sdd.md` changed. If it did, it needs a commit. Leave that to them unless they've granted it.
- That the plugin is updated on **this machine only**. Teammates each run `/sdd:sync`, or turn on auto-update for the marketplace under `/plugin` → Marketplaces.
