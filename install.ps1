# AI 에이전트 팀 키트 설치 (Windows PowerShell)
# 사용법:  powershell -ExecutionPolicy Bypass -File .\install.ps1 -TeamFolder "D:\AI팀"
#   -TeamFolder : 팀장(Claude Code)이 일할 폴더. 규칙 문서와 과제 폴더가 여기에 생깁니다.
#   -SkipAigit  : AIGIT 설치·패치를 건너뛰고 팀 폴더만 만듭니다.
# 이 스크립트는 비밀번호·API 키를 묻거나 저장하지 않습니다.
param(
  [Parameter(Mandatory = $true)][string]$TeamFolder,
  [switch]$SkipAigit
)
$ErrorActionPreference = 'Stop'
$Kit = Split-Path -Parent $MyInvocation.MyCommand.Path
$App = Join-Path $HOME '.agenttalk\app'

function Step($n, $msg) { Write-Host ""; Write-Host "[$n] $msg" -ForegroundColor Cyan }
function Ok($msg) { Write-Host "  OK  $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "  !!  $msg" -ForegroundColor Yellow }
function Has($cmd) { return [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

Step 1 '준비물 확인'
if (-not (Has 'node')) { throw 'Node.js 가 없습니다. https://nodejs.org 에서 22.18 이상(LTS)을 설치한 뒤 다시 실행하세요.' }
$nv = (node --version).TrimStart('v').Split('.')
if ([int]$nv[0] -lt 22 -or ([int]$nv[0] -eq 22 -and [int]$nv[1] -lt 18)) { throw "Node.js 22.18 이상이 필요합니다 (지금 $(node --version))." }
Ok "Node.js $(node --version)"
if (Has 'claude') { Ok 'Claude Code 있음' } else { throw 'Claude Code 가 없습니다. https://claude.com/claude-code 안내대로 설치하세요.' }
if (Has 'codex') { Ok 'Codex 있음' } else { Warn 'Codex 가 없습니다. 팀원 Codex 를 쓰려면 나중에 설치하세요 (없어도 계속 진행).' }

if (-not $SkipAigit) {
  Step 2 'AIGIT(에이지트) 설치 — 원본은 github.com/beyondworks/aigit (MIT)'
  if (Test-Path (Join-Path $App 'aigit.mjs')) {
    Ok "이미 설치됨: $App"
  } else {
    claude plugin marketplace add beyondworks/aigit
    claude plugin install aigit@aigit
    # 2026-12-14 실제 첫 설치 기록: 플러그인을 깐 직후에는 ~/.agenttalk 이 아직 없고,
    # 프로그램은 플러그인 보관 폴더에만 있다. 거기서 setup 을 돌리면 ~/.agenttalk/app 이 생기고 서버가 뜬다.
    $cache = Get-ChildItem (Join-Path $HOME '.claude\plugins\cache\aigit') -Recurse -Filter 'aigit.mjs' -ErrorAction SilentlyContinue |
      Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $cache) { throw '플러그인 보관 폴더에서 aigit.mjs 를 찾지 못했습니다. 위 claude plugin 명령의 오류를 확인하세요.' }
    node $cache.FullName setup
    if (-not (Test-Path (Join-Path $App 'aigit.mjs'))) { throw "setup 뒤에도 $App 가 없습니다. Claude Code 에서 '에이지트 상태 알려줘' 라고 한 뒤 다시 실행하세요." }
    Ok "설치됨: $App"
  }
  node (Join-Path $App 'aigit.mjs') setup
  Ok '로그인할 때 대화방 서버가 자동으로 뜨게 등록 (이미 돼 있으면 그대로)'

  Step 3 'Windows 고장 수리 + 팀장 규칙 패치 (원본은 *.teamkit-orig 로 백업)'
  node (Join-Path $Kit 'patches\apply.mjs')
  Ok '패치 끝. 되돌리려면 uninstall.ps1'

  Step 4 'Claude Code · Codex 를 대화방에 연결'
  node (Join-Path $App 'aigit.mjs') connect claude
  if (Has 'codex') { node (Join-Path $App 'aigit.mjs') connect codex }
}

Step 5 "팀 폴더 만들기: $TeamFolder"
New-Item -ItemType Directory -Force -Path $TeamFolder | Out-Null
$copied = 0
Get-ChildItem -Recurse -File (Join-Path $Kit 'templates\team') | ForEach-Object {
  $rel = $_.FullName.Substring((Join-Path $Kit 'templates\team').Length + 1)
  $dst = Join-Path $TeamFolder $rel
  New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
  if (Test-Path $dst) { Warn "이미 있어 그대로 둠: $rel" } else { Copy-Item $_.FullName $dst; $copied++ }
}
Ok "$copied 개 파일 복사 (있던 파일은 덮어쓰지 않음)"

$skillDst = Join-Path $HOME '.claude\skills\mbo'
New-Item -ItemType Directory -Force -Path $skillDst | Out-Null
if (Test-Path (Join-Path $skillDst 'SKILL.md')) { Warn 'MBO 스킬이 이미 있어 그대로 둠' } else { Copy-Item (Join-Path $Kit 'skills\mbo\SKILL.md') $skillDst; Ok "MBO 스킬 설치: $skillDst" }

Step 6 '남은 일 (사람이 직접 해야 하는 것)'
Write-Host @"
  1. 팀 폴더에서 Claude Code 를 여세요:   cd "$TeamFolder" ; claude
     → CLAUDE.md 를 읽고 「팀장」 으로 일을 시작합니다.
  2. 대화방 화면 열기:  node "$App\aigit.mjs" open   (http://127.0.0.1:48610)
  3. 뮤즈·피클·클로드 듀엣 연결과 휴대폰 접속은 로그인이 필요해 사람이 직접 합니다.
     교본 5장과 docs/연결가이드.md 를 따라 하세요. 비밀번호는 절대 AI 에게 주지 마세요.
"@
