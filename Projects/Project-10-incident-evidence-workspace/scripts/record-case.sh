#!/usr/bin/env bash
# Records chain-of-custody metadata after terraform apply.
set -euo pipefail
cd "$(dirname "$0")/.."

notes=docs/case-notes.md
{
  echo
  echo "## Apply record"
  echo "- Recorded (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "- Apply commit: $(git rev-parse HEAD)"
  echo "- Operator: $(git config user.name)"
  echo "- Collection start (UTC): recorded by the collection playbook"
  echo
  echo '```'
  terraform -chdir=terraform output
  echo '```'
} >> "$notes"
tail -n 40 "$notes"
