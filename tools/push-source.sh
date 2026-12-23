#!/usr/bin/env bash
# Commits a project folder and pushes it to its PRIVATE source repo.
#
#   MESSAGE="what changed" bash tools/push-source.sh <project folder> <repo>      e.g. C:/dev/cold-boot cold-boot-source
#
# The project's .gitignore decides what goes in. Refuses files over 95 MB, and refuses to push to a repo that is not private.
set -euo pipefail
dir="$(cd "$1" && pwd)"; repo="$2"; owner="DemiDummy"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; source "$here/safe-commit.sh"
[ -f "$dir/.gitignore" ] || { echo "No .gitignore in $dir: decide first what stays out." >&2; exit 1; }
[ -d "$dir/.git" ] || git init --quiet -b main "$dir"
safe_settings "$dir"
big="$(cd "$dir" && git ls-files -co --exclude-standard -z | xargs -0 -r -n 200 du -m 2>/dev/null | awk '$1 > 95' || true)"
[ -z "$big" ] || { printf 'Too large for GitHub:\n%s\n' "$big" >&2; exit 1; }

gh repo view "$owner/$repo" >/dev/null 2>&1 || gh repo create "$owner/$repo" --private >/dev/null
[ "$(gh repo view "$owner/$repo" --json visibility --jq .visibility)" = PRIVATE ] || { echo "$repo is not private, nothing pushed." >&2; exit 1; }
git -C "$dir" remote get-url origin >/dev/null 2>&1 || git -C "$dir" remote add origin "git@github.com:$owner/$repo.git"

message="${MESSAGE:-Update}

Co-Authored-By: Claude Code <noreply@anthropic.com>"
safe_commit "$dir" "$message" || echo "Nothing new to commit in $dir"
git -C "$dir" push --quiet -u origin HEAD:main
echo "Pushed $(git -C "$dir" rev-parse --short HEAD) to $owner/$repo (private), $(git -C "$dir" ls-files | wc -l) files"
