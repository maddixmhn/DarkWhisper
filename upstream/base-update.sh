#!/usr/bin/env bash
# Brings the newest release of the project we started from into this one and keeps our changes.
# base.tsv: repository, commit we are on, version. Workflows (.github) are never taken over.
# ./base-update.sh [report.md]   exit 0 up to date or applied cleanly, 2 conflicts (nothing changed)
set -euo pipefail
report=$(cd "$(dirname "${1:-/dev/null}")" && pwd)/$(basename "${1:-/dev/null}"); cd "$(dirname "$0")"; here=$(pwd); top=$(git rev-parse --show-toplevel)
IFS=$'\t' read -r repo old was < base.tsv
version=$(gh api "repos/$repo/releases/latest" -q .tag_name); new=$(gh api "repos/$repo/commits/$version" -q .sha)
ahead=$(gh api "repos/$repo/compare/$old...$new" -q '"\(.status) \(.ahead_by)"')
case $ahead in ahead\ *) ;; *) echo "Already at or past $repo $version." | tee "$report"; exit 0;; esac
cd "$top"; url=https://github.com/$repo.git
git fetch -q --depth 1 "$url" "$old" "$new"
patch=$(mktemp); trap 'rm -f "$patch"' EXIT
git diff --binary --full-index "$old" "$new" -- . ':(exclude).github' > "$patch"
if git apply -3 --index "$patch" 2> "$patch.log"; then
  printf '%s\t%s\t%s\n' "$repo" "$new" "$version" > "$here/base.tsv"; git add "$here/base.tsv"
  echo "$repo: ${was} to $version, ${ahead#ahead } commits, applied without conflicts. Build and test before merging." | tee "$report"
else
  { echo "$repo $version has ${ahead#ahead } new commits. These files need a person:"; echo; git diff --name-only --diff-filter=U | sed 's/^/- /'; grep '^error' "$patch.log" | sort -u | head -40 | sed 's/^/- /' || true; } | tee "$report"
  git reset -q --hard; exit 2
fi
