@echo off
chcp 65001 >nul
rem Windows: 이 파일을 더블클릭하면 KluZTD 설치 파일을 만들고 설치 마법사를 엽니다.
rem 새 버전을 받은 뒤(git pull)에 다시 누르면 업데이트됩니다. 데이터는 그대로입니다.
cd /d "%~dp0"

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js 가 필요합니다. https://nodejs.org 에서 LTS 를 설치한 뒤 다시 실행하세요.
  start https://nodejs.org/
  pause
  exit /b 1
)

where pnpm >nul 2>nul
if errorlevel 1 (
  echo pnpm 준비 중...
  call corepack enable 2>nul || call npm install -g pnpm
)

echo 의존성 설치 중... (처음엔 1~3분)
call pnpm install || goto :fail
call pnpm app:install || goto :fail
echo.
echo 이 창은 닫아도 됩니다.
pause
exit /b 0

:fail
echo.
echo 설치하지 못했습니다. 위 메시지를 확인하세요.
pause
exit /b 1
