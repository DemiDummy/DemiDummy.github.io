# Used by release-game.sh and push-source.sh.
# Git on this PC has written damaged compressed copies of large files (`inflate: data stream error`). So objects are stored without
# compression, and every one is read back before anything is pushed: a damaged one is written again from the file.

safe_settings() {   # <repo folder>
    git -C "$1" config core.compression 0; git -C "$1" config pack.compression 0; git -C "$1" config pack.threads 1; git -C "$1" config gc.auto 0
    git -C "$1" config core.autocrlf false; git -C "$1" config core.longpaths true
    git -C "$1" config user.name "DemiDummy"; git -C "$1" config user.email "106635008+DemiDummy@users.noreply.github.com"
}

safe_commit() {   # <repo folder> <message>   returns 1 if there is nothing new
    local dir="$1" bad h f
    safe_settings "$dir"
    git -C "$dir" add -A
    git -C "$dir" diff --cached --quiet && return 1
    git -C "$dir" commit --quiet -m "$2"
    for round in 1 2 3 4; do
        bad="$(git -C "$dir" fsck --no-dangling 2>&1 | grep -oE "corrupt loose object '[0-9a-f]{40}'" | grep -oE "[0-9a-f]{40}" | sort -u || true)"
        [ -n "$bad" ] || break
        for h in $bad; do
            f="$(git -C "$dir" ls-tree -r HEAD | grep "$h" | cut -f2 | head -1)"; [ -n "$f" ] || continue
            echo "Writing a damaged copy of $f again" >&2
            rm -f "$dir/.git/objects/${h:0:2}/${h:2}"; git -C "$dir" hash-object -w "$dir/$f" >/dev/null
        done
    done
    if git -C "$dir" fsck --no-dangling 2>&1 | grep -E "corrupt|missing|error" >&2; then echo "The repository is damaged, nothing pushed." >&2; exit 1; fi
}
