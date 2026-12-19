# AI 에이전트 팀 키트 되돌리기 (Windows PowerShell)
# 사용법:  powershell -ExecutionPolicy Bypass -File .\uninstall.ps1 [-RemoveAigit]
#   기본      : 이 키트가 AIGIT 에 붙인 패치만 원래대로 돌립니다. 팀 폴더·대화 기록은 지우지 않습니다.
#   -RemoveAigit : AIGIT 플러그인도 제거합니다 (대화 기록 ~/.agenttalk 은 남김).
param([switch]$RemoveAigit)
$ErrorActionPreference = 'Stop'
$Kit = Split-Path -Parent $MyInvocation.MyCommand.Path
$App = Join-Path $HOME '.agenttalk\app'

if (Test-Path $App) { node (Join-Path $Kit 'patches\apply.mjs') --revert } else { Write-Host 'AIGIT 이 설치되어 있지 않습니다.' }

if ($RemoveAigit) {
  claude plugin uninstall aigit@aigit
  $startup = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup'
  Get-ChildItem $startup -Filter 'com.aigit.*.vbs' -ErrorAction SilentlyContinue | ForEach-Object { Remove-Item $_.FullName; Write-Host "자동 실행 끔: $($_.Name)" }
  Write-Host '대화 기록(~/.agenttalk)은 남겨 두었습니다. 필요 없으면 직접 지우세요.'
}
Write-Host 'MBO 스킬(~/.claude/skills/mbo)과 팀 폴더는 그대로 두었습니다.'
