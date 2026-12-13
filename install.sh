#!/bin/bash
# KluZTD 맥 앱 설치 — 터미널에 아래 한 줄을 붙여 넣으면 됩니다 (git·Node 필요 없음)
#   curl -fsSL https://xxrthscrclz.github.io/KluZTD/install.sh | bash
#
# 최신 릴리스의 dmg 를 받아 /Applications/KluZTD.app 에 설치하고 엽니다.
# 브라우저로 받은 앱은 애플 공증이 없어서 macOS 가 막지만, 이렇게 받으면 그 표시(격리)가 없어 바로 열립니다.
# 다시 실행하면 최신 버전으로 업데이트되고, 데이터(~/Library/Application Support/KluZTD)는 그대로입니다.
set -euo pipefail

REPO="xxrthscrclz/KluZTD"
APP="/Applications/KluZTD.app"

if [ "$(uname -s)" != "Darwin" ]; then
  echo "맥 전용 설치 스크립트입니다. 윈도우는 https://github.com/$REPO/releases 에서 KluZTD-Windows-Setup.exe 를 받으세요."
  exit 1
fi

if [ "$(uname -m)" = "arm64" ] || sysctl -n sysctl.proc_translated 2>/dev/null | grep -q 1; then
  FILE="KluZTD-mac-arm64.dmg"
else
  FILE="KluZTD-mac-x64.dmg"
fi

TMP="$(mktemp -d)"
MNT=""
cleanup() {
  [ -n "$MNT" ] && hdiutil detach -quiet "$MNT" 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "▶ KluZTD 내려받는 중… ($FILE)"
curl -fL --progress-bar -o "$TMP/$FILE" "https://github.com/$REPO/releases/latest/download/$FILE"

MNT="$(hdiutil attach -nobrowse -readonly "$TMP/$FILE" | tail -1 | awk -F'\t' '{print $NF}')"

if pgrep -f "KluZTD.app/Contents/MacOS/KluZTD$" >/dev/null 2>&1; then
  echo "▶ 켜져 있는 KluZTD 종료"
  osascript -e 'tell application "KluZTD" to quit' >/dev/null 2>&1 || true
  for _ in $(seq 1 20); do
    pgrep -f "KluZTD.app/Contents/MacOS/KluZTD$" >/dev/null 2>&1 || break
    sleep 0.5
  done
fi
# 응답 없이 멈춰 있는 예전 실행이 남아 있으면 새로 열어도 그쪽으로 넘어가 버린다 — 강제로 정리
pkill -9 -f "KluZTD.app/Contents/" >/dev/null 2>&1 || true

echo "▶ $APP 에 설치"
SUDO=""
[ -w /Applications ] || SUDO="sudo"
$SUDO rm -rf "$APP"
$SUDO ditto "$MNT/KluZTD.app" "$APP"
# 예전에 브라우저로 받아 둔 앱이 막혀 있던 경우까지 풀어 준다
$SUDO xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

open "$APP"
echo "✓ 설치 완료 — 응용 프로그램(Launchpad·Spotlight)에서 KluZTD 로 열 수 있습니다."
