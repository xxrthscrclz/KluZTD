#!/bin/bash
# macOS: 이 파일을 더블클릭하면 KluZTD 앱을 빌드해서 응용 프로그램 폴더에 설치하고 엽니다.
# 처음 한 번만 하면 되고, 새 버전을 받은 뒤(git pull)에 다시 누르면 업데이트됩니다. 데이터는 그대로입니다.
cd "$(dirname "$0")"

export PATH="/usr/local/bin:/opt/homebrew/bin:$HOME/.nvm/versions/node/$(ls "$HOME/.nvm/versions/node" 2>/dev/null | tail -1)/bin:$HOME/Library/pnpm:$PATH"

if ! command -v node >/dev/null 2>&1; then
  osascript -e 'display alert "KluZTD" message "Node.js 가 필요합니다.\nhttps://nodejs.org 에서 LTS 를 설치한 뒤 다시 실행하세요."'
  open "https://nodejs.org/"
  exit 1
fi

if ! command -v pnpm >/dev/null 2>&1; then
  echo "pnpm 준비 중…"
  corepack enable 2>/dev/null || npm install -g pnpm || exit 1
fi

echo "의존성 설치 중… (처음엔 1~3분)"
pnpm install || exit 1

pnpm app:install || { echo; echo "설치하지 못했습니다. 위 메시지를 확인하세요."; read -n 1 -s -r -p "아무 키나 누르면 닫힙니다"; exit 1; }

echo
echo "이 창은 닫아도 됩니다."
