#!/usr/bin/env bash
# lovstol/our-calendar 저장소가 준비된 뒤 실행하는 배포 스크립트
set -euo pipefail
cd "$(dirname "$0")"
REPO=lovstol/our-calendar

gh repo view "$REPO" --json name,visibility,defaultBranchRef >/dev/null

if ! git remote get-url origin >/dev/null 2>&1; then
  git remote add origin "https://github.com/$REPO.git"
fi

git push -u origin main

# GitHub Pages 활성화 (앱에 Pages 권한이 있으면 성공, 없으면 저장소 설정에서 직접 켜야 함)
gh api -X POST "repos/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' 2>/dev/null \
  || echo "PAGES_API_FORBIDDEN: 저장소 Settings → Pages → Source: Deploy from a branch → main / (root) → Save 로 켜 주세요"

sleep 25
curl -s -o /dev/null -w "%{http_code}\n" -L "https://lovstol.github.io/our-calendar/"
