#!/usr/bin/env bash
# Measure cognitive/cyclomatic complexity of Java methods with PMD, using the
# ruleset bundled with this skill. Args: one or more .java files/dirs.
# No args → uncommitted (working tree vs HEAD) + untracked .java files.
set -uo pipefail

ruleset="$(cd "$(dirname "$0")/.." && pwd)/assets/pmd-ruleset.xml"

if ! command -v pmd >/dev/null 2>&1; then
  echo "pmd not on PATH — skip measurement, estimate by reading (see SKILL.md compatibility)." >&2
  exit 0
fi

targets=("$@")
if [ "${#targets[@]}" -eq 0 ]; then
  while IFS= read -r f; do targets+=("$f"); done < <(
    git diff --name-only --diff-filter=d HEAD -- '*.java' 2>/dev/null
    git ls-files --others --exclude-standard -- '*.java' 2>/dev/null)
fi
[ "${#targets[@]}" -eq 0 ] && { echo "No .java targets."; exit 0; }

dargs=()
for t in "${targets[@]}"; do [ -e "$t" ] && dargs+=("-d" "$t"); done
[ "${#dargs[@]}" -eq 0 ] && { echo "No existing .java targets."; exit 0; }

pmd check -R "$ruleset" "${dargs[@]}" -f text --no-cache --no-progress
exit 0
