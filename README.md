# Spec-Driven Development for Claude Code

A Claude Code plugin that takes a feature from idea to merged PR with **GitHub issues as the spec**: plan it, build it, review it, revise it. There are no spec files in your repo to go stale.

It works with any language or framework. Your project's details live in one file in your repo, and the workflow itself lives here, so you can update it without losing your settings.

![The workflow: skills, read-only agents, two spec modes, and the gates between them](docs/workflow.svg)

## Set up a repo

You need [Claude Code](https://code.claude.com), the [`gh` CLI](https://cli.github.com) signed in, and a GitHub repo with issues enabled. In Claude Code, from your repo:

```
/plugin marketplace add MC3-Technologies/spec-driven-development
/plugin install sdd@spec-driven-development
/reload-plugins
/sdd:init
```

`/sdd:init` reads your project, asks about what it can't work out, and writes:

| File | Holds |
|---|---|
| `sdd.md` | Repo, stack, roles, conventions, security context, design system |
| `CLAUDE.md` | Your typecheck, lint, build and test commands, and the git rules |
| `.claude/settings.json` | The entry that declares the plugin for your team |

Review and commit them. Teammates then run this once in their clone:

```
claude plugin install sdd@spec-driven-development --scope project
```

## Get updates

```
/sdd:sync
```

This installs the latest version, tells you what changed, and adds anything new the workflow needs to `sdd.md`. It never changes what you've already filled in. Each person syncs their own machine. To skip the manual step, turn on auto-update under `/plugin` → Marketplaces.

Every commit to `main` here is a release. If you'd rather choose when changes reach you, fork this repo and install from the fork.

## Use it

Describe what you want, or name the skill.

| Say | Skill | What happens |
|---|---|---|
| "Let's plan a feature" | `sdd:spec-planning` | A design conversation that ends in an overview issue and sub-issues, detailed enough to build from |
| "Spec this for a junior" | `sdd:spec-planning-learning` | A spec that states outcomes only. The dev designs it and gets that approved before any code |
| "Let's implement #42" | `sdd:spec-implementation` | Branch, test-first build, checks, a list of what to look at, PR |
| "Do a full review" | `sdd:full-review` | Spec, code and security reviews in parallel, merged into one table with steps to reproduce each finding |
| "The spec is out of date" | `sdd:spec-revision` | Unbuilt specs are edited. Shipped specs are amended, never rewritten |
| Any UI work | `sdd:frontend-design` | Your design system applied, then a short list of what needs a human eye |

Two defaults to know about:

- **Claude doesn't commit, push or merge** unless you say so for that piece of work, and it never adds an AI signature. Saying "go fully through" on a spec lets it go as far as an open PR. It never merges into `main`.
- **You check the browser, not Claude.** It runs your typecheck, lint, build and tests, then tells you what to look at. Say "use Playwright" to have it do that part too.

[docs/design.md](docs/design.md) explains why it works this way.

## Moving from the copied-in version

If your repo has `claude/skills/` and `.claude/agents/` from the older toolkit, run `/sdd:init`. It moves your project's values into `sdd.md`, shows you any rules your team added, and removes the old copies once you approve the list.

## Contributing

Skills are in `skills/`, review agents in `agents/`. Keep project details out of both: anything that varies by repo belongs in `skills/init/sdd-template.md`, where `/sdd:sync` will pick it up. Before opening a PR:

```
scripts/check.sh && claude plugin validate .
```

## License

[MIT](LICENSE)
