#!/usr/bin/env bash
# Bump the latest semantic version git tag (vMAJOR.MINOR.PATCH) and create the next one.
#
# Usage: tools/bump_version.sh <major|minor|patch> [--push] [--dry-run]
#   major|minor|patch  which part of the version to increase
#   --push             push the new tag to origin after creating it
#   --dry-run          print the new tag and exit without creating anything
#
# With no existing vX.Y.Z tag the base is v0.0.0, so the first bump gives v0.0.1, v0.1.0 or v1.0.0.
set -euo pipefail

part=""; push=0; dry=0
for arg in "$@"; do
  case "$arg" in
    major|minor|patch) part="$arg" ;;
    --push) push=1 ;;
    --dry-run) dry=1 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; exit 2 ;;
  esac
done
[ -n "$part" ] || { echo "Usage: $0 <major|minor|patch> [--push] [--dry-run]" >&2; exit 2; }

git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not inside a git repository." >&2; exit 1; }

if [ "$dry" -eq 0 ] && [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "Working tree has uncommitted changes. Commit or stash them first." >&2
  exit 1
fi

latest=$(git tag --list 'v[0-9]*.[0-9]*.[0-9]*' --sort=-v:refname | head -n1)
latest=${latest:-v0.0.0}
IFS=. read -r major minor patch <<<"${latest#v}"

case "$part" in
  major) major=$((major + 1)); minor=0; patch=0 ;;
  minor) minor=$((minor + 1)); patch=0 ;;
  patch) patch=$((patch + 1)) ;;
esac
next="v${major}.${minor}.${patch}"

echo "Latest tag: $latest"
echo "New tag:    $next"
[ "$dry" -eq 1 ] && exit 0

git tag -a "$next" -m "Release $next"
echo "Created tag $next on $(git rev-parse --short HEAD)"

if [ "$push" -eq 1 ]; then
  git push origin "$next"
else
  echo "Not pushed. Run: git push origin $next"
fi
