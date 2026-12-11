#!/usr/bin/env bash
# 일월서재 사주 웹앱 GitHub Pages 배포 (재실행 안전)
# 전제: seongho0022-ops/ilwol-saju 저장소가 존재해야 함(Pickle App은 저장소 생성 권한 없음).
# 사용: bash deploy/ilwol-saju/deploy.sh
set -u
OWNER=seongho0022-ops
REPO=ilwol-saju
URL="https://${OWNER}.github.io/${REPO}/"
HERE="$(cd "$(dirname "$0")" && pwd)"

echo "== 1. 저장소 확인"
if ! gh api "/repos/${OWNER}/${REPO}" --jq '.full_name + " | private=" + (.private|tostring)' 2>/dev/null; then
  echo "저장소 ${OWNER}/${REPO} 가 없거나 접근할 수 없습니다."
  echo "GitHub 웹에서 Public 저장소를 먼저 만들어 주세요: https://github.com/new?name=${REPO}&owner=${OWNER}"
  exit 1
fi

echo "== 2. 푸시 (main)"
cd "$HERE" || exit 1
git remote remove origin 2>/dev/null
git remote add origin "https://github.com/${OWNER}/${REPO}.git"
git push -u origin main || exit 1

echo "== 3. Pages 활성화 시도 (main / 루트)"
gh api -X POST "/repos/${OWNER}/${REPO}/pages" \
  -f "source[branch]=main" -f "source[path]=/" 2>&1 | head -5 || true

echo "== 4. 상태 확인"
for i in $(seq 1 20); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$URL")
  echo "  [$i] $URL -> $code"
  [ "$code" = "200" ] && break
  sleep 10
done
echo "== 끝. 200이 아니면 GitHub 웹 Settings > Pages 에서 main / (root) 로 켜 주세요."
