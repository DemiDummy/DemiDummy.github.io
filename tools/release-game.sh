#!/usr/bin/env bash
# Publishes a built browser game to its public Pages repo: https://demidummy.github.io/<repo>/
#
#   bash tools/release-game.sh <game folder> <repo> [built folder, default dist]
#
# The public repo holds nothing but the built game and a README, taken from <game folder>/SITE_README.md. The source goes to a private
# repo (tools/push-source.sh). Each release is one commit under GitHub's no-reply address, so no personal email is published.
# Creates the repo and turns Pages on the first time. Build and check the game before calling this.
set -euo pipefail
game="$(cd "$1" && pwd)"; repo="$2"; built="$game/${3:-dist}"
owner="DemiDummy"; site_repo="git@github.com:$owner/$repo.git"; site_url="https://demidummy.github.io/$repo/"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[ -f "$built/index.html" ] || { echo "No index.html in $built: build the game first." >&2; exit 1; }
[ -f "$game/SITE_README.md" ] || { echo "Write $game/SITE_README.md first: what the game is, how to play, credits." >&2; exit 1; }
big="$(find "$built" -type f -size +95M)"; [ -z "$big" ] || { echo "Too large for GitHub (100 MB a file): $big" >&2; exit 1; }
if grep -rIlE "@gmail\.com|C:[\\/]+(Users|dev)[\\/]" "$built" >&2; then echo "The files above name a private address or a folder on this PC." >&2; exit 1; fi

work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
if gh repo view "$owner/$repo" >/dev/null 2>&1; then
    git clone --quiet --depth 1 "$site_repo" "$work"
else
    git init --quiet -b main "$work"; git -C "$work" remote add origin "$site_repo"
    gh repo create "$owner/$repo" --public --description "$(sed -n 's/^> //p' "$game/SITE_README.md" | head -1)" --homepage "$site_url" >/dev/null
fi

find "$work" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -r "$built/." "$work/"; cp "$game/SITE_README.md" "$work/README.md"; touch "$work/.nojekyll"
source "$here/safe-commit.sh"
safe_commit "$work" "${MESSAGE:-Release}" || { echo "The site already has this build: $site_url"; exit 0; }
git -C "$work" push --quiet origin HEAD:main
gh api "repos/$owner/$repo/pages" >/dev/null 2>&1 || gh api -X POST "repos/$owner/$repo/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null
echo "Released to $site_url (GitHub takes a minute or two)"
