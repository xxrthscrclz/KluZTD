/**
 * 앱을 빌드해서 이 컴퓨터에 설치한다.  `pnpm app:install`
 * (더블클릭용: macOS `KluZTD 앱 설치.command`, Windows `KluZTD 앱 설치.cmd`)
 *
 * - macOS:   release.noindex/mac*\/KluZTD.app → /Applications/KluZTD.app (켜져 있으면 끄고 바꾼 뒤 다시 연다)
 * - Windows: release.noindex/KluZTD-Windows-Setup.exe 를 실행 (설치 마법사)
 * 데이터 파일은 앱 밖에 있어서 다시 설치해도 그대로다.
 */
import { execSync, spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const run = (cmd) => execSync(cmd, { cwd: root, stdio: 'inherit' });
const step = (msg) => console.log(`\n▶ ${msg}`);

if (process.platform === 'darwin') {
  step('앱 빌드 (1~2분)');
  run('pnpm app:dist');

  const built = ['mac-arm64', 'mac', 'mac-universal']
    .map((d) => path.join(root, 'release.noindex', d, 'KluZTD.app'))
    .find((p) => fs.existsSync(p));
  if (!built) throw new Error('release.noindex/ 에서 KluZTD.app 을 찾지 못했습니다');

  step('켜져 있는 KluZTD 종료');
  try {
    execSync(`osascript -e 'if application "KluZTD" is running then tell application "KluZTD" to quit'`);
  } catch {
    /* 안 켜져 있음 */
  }
  // 완전히 꺼질 때까지 (최대 10초) — 덜 꺼진 채로 새 앱을 열면 한 개만 뜨는 잠금에 걸려 바로 닫힌다
  for (let i = 0; i < 20; i++) {
    try {
      execSync('pgrep -f "KluZTD.app/Contents/MacOS/KluZTD$"', { stdio: 'ignore' });
      execSync('sleep 0.5');
    } catch {
      break; // 프로세스 없음
    }
  }

  const target = '/Applications/KluZTD.app';
  step(`${target} 에 설치`);
  fs.rmSync(target, { recursive: true, force: true });
  execSync(`ditto "${built}" "${target}"`);
  // 아이콘이 바뀌었을 수 있으니 Finder·Dock 에 다시 알린다
  try {
    execSync(`/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "${target}"`);
  } catch {
    /* 없어도 됨 */
  }
  execSync(`open "${target}"`);
  console.log('\n✓ 설치 완료 — 응용 프로그램(Launchpad·Spotlight)에서 KluZTD 로 열 수 있습니다.');
} else if (process.platform === 'win32') {
  step('설치 파일 빌드 (2~3분)');
  run('pnpm app:win');
  const setup = path.join(root, 'release.noindex', 'KluZTD-Windows-Setup.exe');
  if (!fs.existsSync(setup)) throw new Error('release.noindex\\KluZTD-Windows-Setup.exe 를 찾지 못했습니다');
  step('설치 마법사 실행');
  spawn(setup, { detached: true, stdio: 'ignore' }).unref();
  console.log('\n✓ 설치 마법사를 따라 진행하세요. 끝나면 시작 메뉴·바탕화면의 KluZTD 로 엽니다.');
} else {
  console.log('이 운영체제는 앱 설치를 지원하지 않습니다. `pnpm dev` 로 브라우저에서 쓰세요.');
  process.exit(1);
}
