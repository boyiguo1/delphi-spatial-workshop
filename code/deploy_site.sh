#!/usr/bin/env bash
# Build the lesson and publish the rendered site to the gh-pages branch.
#
#   code/deploy_site.sh              # build (only changed episodes), then publish
#   code/deploy_site.sh --no-build   # publish site/docs as it is
#
# GitHub Pages serves gh-pages at https://boyi-guo.com/delphi-spatial-workshop/
# (the custom domain comes from the boyiguo1.github.io repository).
# Each deploy replaces gh-pages with a single commit, so old copies of the
# rendered images do not accumulate in the repository.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [ "${1:-}" != "--no-build" ]; then
    Rscript code/build_site.R
fi
[ -f site/docs/index.html ] || { echo "site/docs has no index.html; build first." >&2; exit 1; }

rev=$(git rev-parse --short HEAD)
if [ -n "$(git status --porcelain -- episodes learners instructors profiles config.yaml index.md links.md)" ]; then
    rev="$rev + uncommitted changes"
fi

tmp=$(mktemp -d)
branch="gh-pages-deploy-$$"
cleanup() {
    git worktree remove --force "$tmp" 2>/dev/null || rm -rf "$tmp"
    git branch -D "$branch" >/dev/null 2>&1 || true
}
trap cleanup EXIT

git worktree add -q --detach "$tmp"
(
    cd "$tmp"
    git checkout -q --orphan "$branch"
    git rm -rqf . >/dev/null
    rsync -a --exclude .git "$OLDPWD/site/docs/" ./
    touch .nojekyll          # serve files as-is (no Jekyll processing)
    git add -A
    git commit -q -m "Deploy rendered lesson from $rev"
    git push -q -f origin "HEAD:gh-pages"
)
echo "Published $rev to gh-pages -> https://boyi-guo.com/delphi-spatial-workshop/"
