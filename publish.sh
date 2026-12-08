#!/usr/bin/env bash
# 소스 브랜치에서 실행: 사이트를 빌드해 master 브랜치에 그대로 배포한다.
# GitHub Pages가 master의 파일을 그대로 서비스하므로(.nojekyll) 결과물을 커밋한다.
set -euo pipefail

cd "$(dirname "$0")"

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "커밋되지 않은 변경이 있습니다. 먼저 커밋하세요." >&2
  exit 1
fi

echo "==> 빌드"
JEKYLL_ENV=production bundle exec jekyll build

echo "==> master로 배포"
tmp="$(mktemp -d)"
cleanup() { git worktree remove --force "$tmp" >/dev/null 2>&1 || rm -rf "$tmp"; }
trap cleanup EXIT

git fetch origin master --quiet
git worktree add --detach "$tmp" origin/master --quiet 2>/dev/null || git worktree add --detach "$tmp" master --quiet

find "$tmp" -mindepth 1 -maxdepth 1 -not -name .git -not -name README.md -exec rm -rf {} +
cp -a _site/. "$tmp"/

git -C "$tmp" add -A
if git -C "$tmp" diff --cached --quiet; then
  echo "변경 없음 — 배포할 것이 없습니다."
  exit 0
fi
git -C "$tmp" commit -q -m "Publish site $(date '+%Y-%m-%d %H:%M')"
git -C "$tmp" push origin HEAD:master
echo "==> 완료: https://jw2471358.github.io/"
