# SDD project values

The `sdd` plugin's skills and agents read this file. This repo owns it: `/sdd:sync` adds sections
the workflow newly needs and never changes what's already here.

## Project

| Token | Value |
|---|---|
| `<org>/<repo>` | |
| Default branch | |
| `<dev-server-command>` | |
| `<dev-server-url>` | |
| `<service-layer-path>` | |
| `<backend-compute>` | |
| `<data-layer>` | |
| `<auth-system>` | |

## Roles

<!-- One row per authenticated role, most privileged first. The first is <role-a>, the second
     <role-b>. Write "none" if the app has no sign-in. -->

| Role | Route or folder |
|---|---|

## Companion repos

<!-- <companion-repos>: other repos that features here often change too, as org/repo. For each: which side owns the
     contract (the API), and its usual local path. Write "none" if there are none. -->

## Preview and release

<!-- Every sub-issue is checked on its PR's preview, then merges to the default branch on its own.
     "Limits" is what a preview can't show or do: missing integrations, synthetic data only, which
     sign-ins work. If there are no previews, write "none" in the first row and fill in the last:
     the dev server, a plan, a test suite. -->

| | |
|---|---|
| Start a preview | |
| Preview URL | |
| Data and sign-in | |
| Limits | |
| Merging to the default branch releases to | |
| If there's no preview, validate with | |

## Workflow adjustments

<!-- Where this repo does the workflow differently: extra sub-issue sections, review categories,
     severity rules, output blocks, release steps. One bullet or subsection each, starting with the
     skill or agent it changes. These win over the plugin. If one gets
     long, put it in sdd/<skill or agent name>.md and link it here with "Read it in full before
     starting". Write "none" if there are none. -->

## Conventions

<!-- For the code reviewer. Cite a real path per point: data-fetching pattern, service/API layer
     and the rule for not bypassing it, how the data-layer client is initialised, framework
     patterns, logging and error handling, house-style rules. -->

## Security context

<!-- For the security reviewer. The authoritative auth check and where it lives, what data is
     sensitive and where it's stored, trust boundaries and entry points, high-impact targets. -->

## Design system

<!-- For UI work. Tokens and where they're defined, palette, utility classes, component library,
     target breakpoints. Write "none" if there isn't one. -->
