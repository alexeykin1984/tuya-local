#!/usr/bin/env bash
set -euo pipefail

upstream=make-all/tuya-local
upstream_commit=$1
release=$(gh api "repos/$upstream/releases/tags/$2")
base=$(jq -er '.tag_name' <<< "$release")
git fetch --quiet --no-tags "https://github.com/$upstream.git" "refs/tags/$base"
base_commit=$(git rev-parse 'FETCH_HEAD^{commit}')
git merge-base --is-ancestor "$base_commit" "$upstream_commit"

printf '## Changes in this fork\n\n- Added support for Red Solution 30S.\n\n'
if [[ "$base_commit" != "$upstream_commit" ]]; then
  printf '## Upstream main since %s\n\n' "$base"
  while IFS=$'\t' read -r sha subject; do
    printf -- '- [%s](https://github.com/%s/commit/%s) %s\n' "${sha:0:7}" "$upstream" "$sha" "$subject"
  done < <(git log --no-merges --format='%H%x09%s' "$base_commit..$upstream_commit")
  printf '\n[Compare upstream commits](https://github.com/%s/compare/%s...%s)\n\n' "$upstream" "$base" "$upstream_commit"
fi
printf '## Upstream release %s\n\n[Original release notes](%s)\n\n' "$base" "$(jq -er '.html_url' <<< "$release")"
jq -r '.body // ""' <<< "$release" |
  sed -E 's/\r$//; s/([ (])#([0-9]+)/\1make-all\/tuya-local#\2/g'
