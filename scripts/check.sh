#!/usr/bin/env bash
# Checks what `claude plugin validate` can't: that sdd: references resolve and project tokens are defined.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0

for ref in $(grep -rhoE 'sdd:[a-z][a-z-]+' skills agents README.md docs | sort -u); do
  n=${ref#sdd:}
  [[ -f skills/$n/SKILL.md || -f agents/$n.md ]] || { echo "unresolved reference: $ref"; fail=1; }
done

for t in 'org>/<repo' dev-server-command dev-server-url service-layer-path backend-compute data-layer auth-system role-a role-b companion-repos; do
  grep -q "<$t>" skills/init/sdd-template.md || { echo "token missing from the template: <$t>"; fail=1; }
done

for f in agents/*.md; do
  grep -qx 'tools: Read, Grep, Glob, Bash' "$f" || { echo "agent must stay read-only: $f"; fail=1; }
done

[[ $fail == 0 ]] && echo ok
exit $fail
