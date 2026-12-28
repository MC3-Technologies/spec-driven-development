# Spec-Driven Development for Claude Code

A Claude Code plugin that takes a feature from idea to merged PR with **GitHub issues as the spec**: plan it, build it, review it, revise it. There are no spec files in your repo to go stale.

It works with any language or framework. Your project's details live in one file in your repo, and the workflow itself lives here, so you can update it without losing your settings.

![The workflow: skills, read-only agents, two spec modes, and the gates between them](docs/workflow.svg)

## Install

Do this once per machine. It covers every repo you have now and any you clone later.

**1. Check you have what it needs:**

- [Claude Code](https://code.claude.com), up to date (`claude update`)
- The [`gh` CLI](https://cli.github.com), signed in (`gh auth status` tells you; `gh auth login` fixes it)

**2. Install the plugin**, from any folder in your terminal:

```bash
claude plugin install sdd --marketplace MC3-Technologies/spec-driven-development
```

**3. Restart Claude Code**, or run `/reload-plugins` in a session that's already open. Type `/sdd` and you should see the skills listed.

**4. Look for an `sdd.md` file at the root of your repo:**

| | What to do |
|---|---|
| **It's there** | You're done. Someone already set this repo up. Go to [Use it](#use-it). |
| **It isn't** | Follow [Set up a repo](#set-up-a-repo). One person does this, once per repo. |

## Set up a repo

Only for a repo with no `sdd.md`. It needs to be on GitHub with issues enabled. Open Claude Code in the repo and run:

```
/sdd:init
```

It reads your project, asks about what it can't work out, and writes:

| File | Holds |
|---|---|
| `sdd.md` | Repo, stack, roles, how previews and releases work, your changes to the workflow, conventions, security context, design system |
| `CLAUDE.md` | Your typecheck, lint, build and test commands, the git rules, and the install command for teammates |
| `.claude/settings.json` | The entry that declares the plugin for this repo |

Read `sdd.md` before you commit it: reviews treat it as the definition of correct. If the repo is public, check its security section especially. Then commit all three. Teammates pull, follow [Install](#install), and they're ready.

## Use it

Describe what you want, or name the skill.

| Say | Skill | What happens |
|---|---|---|
| "Let's plan a feature" | `sdd:spec-planning` | A design conversation that ends in an overview issue and sub-issues, detailed enough to build from and each safe to ship to `main` on its own |
| "Spec this for a junior" | `sdd:spec-planning-learning` | A spec that states outcomes only. The dev designs it and gets that approved before any code |
| "Let's implement #42" | `sdd:spec-implementation` | Branch from `main`, test-first build, checks, PR into `main`, preview, a list of what to look at |
| "Do a full review" | `sdd:full-review` | Spec, code and security reviews in parallel, merged into one table with steps to reproduce each finding |
| "The spec is out of date" | `sdd:spec-revision` | Unbuilt specs are edited. Shipped specs are amended, never rewritten |

Three defaults to know about:

- **Every sub-issue ships to `main` on its own.** There are no overview or feature branches. Each one is checked on its PR's preview deployment, then merged before the next one that depends on it starts. Planning splits the work so `main` is safe after every merge.
- **Claude doesn't commit or push** unless you say so for that piece of work, and it never adds an AI signature. Saying "go fully through" on a spec lets it go as far as an open PR. It never merges: that's always yours.
- **You check the browser, not Claude.** It runs your typecheck, lint, build and tests, then tells you what to look at on the preview. Say "use Playwright" to have it do that part too.

[docs/design.md](docs/design.md) explains why it works this way.

## Get updates

In any repo that's set up, run:

```
/sdd:sync
```

It installs the latest version, tells you what changed, and adds anything new the workflow needs to that repo's `sdd.md`. It's written never to change what you've filled in, and you'll see any edit in the git diff before you commit.

Each person updates their own machine. To skip the manual step, run `/plugin`, open **Marketplaces**, and turn on auto-update.

Every commit to `main` here is a release. If you'd rather choose when changes reach you, fork this repo and install from the fork.

## Make it yours

Everything specific to your repo goes in its `sdd.md`. To change how the workflow behaves there, such as adding a review category, a release step or a branch naming rule, write it under **Workflow adjustments**. Those rules win over the plugin, and updates leave them alone.

Don't copy the skills into your repo. A copy stops updating.

## If something's wrong

| Problem | Fix |
|---|---|
| `/sdd` shows nothing | Restart Claude Code. If it's still missing, run `claude plugin list` and check that `sdd` is there and enabled |
| The install command doesn't know `--marketplace` | Run `claude update`, or use `/plugin marketplace add MC3-Technologies/spec-driven-development` and then `/plugin install sdd@spec-driven-development` inside Claude Code |
| "This repo isn't set up" | There's no `sdd.md` on your branch. Pull or merge `main`. If it isn't there either, run `/sdd:init` |
| Claude can't read or create issues | Run `gh auth status`. The signed-in account needs access to the repo |
| You want it gone | `claude plugin uninstall sdd@spec-driven-development` |

## Moving from the copied-in version

If your repo has `claude/skills/` and `.claude/agents/` from the older toolkit, run `/sdd:init`. It moves your project's values into `sdd.md`, shows you any rules your team added, and removes the old copies once you approve the list.

## Contributing

Skills are in `skills/`, review agents in `agents/`. Keep project details out of both: anything that varies by repo belongs in `skills/init/sdd-template.md`, where `/sdd:sync` will pick it up. Before opening a PR:

```
scripts/check.sh && claude plugin validate .
```

## License

[MIT](LICENSE)
