#!/bin/bash
# Publishes docs/wiki/ to the repository's GitHub wiki.
#
# docs/wiki/ is the source of truth: edit pages there, then run this script (or let the
# Publish Wiki workflow run it on push to main). Links between pages are rewritten from
# `Page.md` to the wiki's `Page` form, and links to repository files become GitHub URLs.
#
# Usage: Scripts/publish-wiki.sh [owner/repo]
#   The repository defaults to $GITHUB_REPOSITORY, then to the `origin` remote. Pass it
#   explicitly in a checkout whose origin is another repository, such as upstream.
#   Set WIKI_REMOTE to override the wiki's git URL (the workflow uses this to add a token).
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
repo="${1:-${GITHUB_REPOSITORY:-}}"
if [ -z "$repo" ]; then
    repo="$(git -C "$root" remote get-url origin | sed -E 's#(git@github.com:|https://github.com/)##; s#\.git$##')"
fi
remote="${WIKI_REMOTE:-git@github.com:$repo.wiki.git}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if ! git clone -q "$remote" "$work/wiki" 2>/dev/null; then
    echo "Couldn't clone the wiki for $repo." >&2
    echo "GitHub creates it when the first page is saved: open https://github.com/$repo/wiki," >&2
    echo "click Create the first page, save it, then run this again." >&2
    exit 1
fi

python3 -I - "$root/docs/wiki" "$work/wiki" "$repo" <<'PY'
import os, re, sys
src, dst, repo = sys.argv[1:4]
pages = sorted(f for f in os.listdir(src) if f.endswith(".md"))

def rewrite(text):
    def fix(m):
        label, target = m.group(1), m.group(2)
        if re.match(r"[a-z]+:", target) or target.startswith("#"):
            return m.group(0)
        path, _, frag = target.partition("#")
        if path in pages:
            new = path[:-3]
        else:
            rel = os.path.normpath(os.path.join("docs/wiki", path))
            new = f"https://github.com/{repo}/blob/main/{rel}"
        return f"[{label}]({new}{'#' + frag if frag else ''})"
    return re.sub(r"\[([^\]]*)\]\(([^)\s]+)\)", fix, text)

for name in os.listdir(dst):
    if name.endswith(".md") and name not in pages:
        os.remove(os.path.join(dst, name))
for name in pages:
    with open(os.path.join(src, name)) as f:
        text = rewrite(f.read())
    with open(os.path.join(dst, name), "w") as f:
        f.write(text)
with open(os.path.join(dst, "_Footer.md"), "w") as f:
    f.write(f"These pages are generated from [`docs/wiki/`](https://github.com/{repo}/tree/main/docs/wiki) "
            "in the repository. To suggest a change, edit the file there.\n")
PY

cd "$work/wiki"
git add -A
if git diff --cached --quiet; then
    echo "Wiki is already up to date."
    exit 0
fi
if [ -n "${GITHUB_ACTIONS:-}" ]; then
    git config user.name "github-actions[bot]"
    git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
fi
git commit -q -m "Publish docs/wiki from ${GITHUB_SHA:-$(git -C "$root" rev-parse --short HEAD)}"
git push -q origin HEAD
echo "Published $(ls -1 *.md | grep -vc '^_') pages to https://github.com/$repo/wiki"
