# AI 에이전트 팀 키트 (Windows)

> AI Agents 들이 한 곳에 모여 작업하는 협업방 만들기

여러 AI(Claude Code, Codex, 뮤즈, 클로드 듀엣 …)를 **한 대화방에 모으고**, Claude Code를 **팀장**으로 세워 팀원에게 일을 나눠 주고 검수하게 만드는 설치 키트입니다.
PR 회사에서 2026년 12월에 실제로 만들고, 연습 과제 하나를 끝까지 돌려 본 결과를 담았습니다.

- 교본(중학생도 읽을 수 있게 쓴 설명서): `docs/교육교본.html`
- 사람이 직접 해야 하는 연결 순서: `docs/연결가이드.md`

## 무엇이 들어 있나

| 폴더 | 내용 |
|---|---|
| `install.ps1` / `uninstall.ps1` | 설치·되돌리기 |
| `patches/` | AIGIT의 Windows 고장 수리 + 「팀장 지시를 따르게」 하는 문구 패치 (원본 자동 백업, 되돌리기 가능) |
| `templates/team/` | 팀장 폴더 틀: `CLAUDE.md`(팀장 안내), 팀 구조·규칙, 결정 기록, 지시서·진행지도·컨펌 요청 양식, Codex 실행 도구 |
| `skills/mbo/` | 모든 과제를 「목표서 → 승인 → 실행 → 달성/부분달성/미달성」으로 다루는 Claude Code 스킬 |
| `docs/` | 교본, 연결 가이드 |

## 설치 (10분)

**준비물:** Windows 10/11, [Node.js](https://nodejs.org) 22.18 이상, [Claude Code](https://claude.com/claude-code), (선택) Codex

```powershell
git clone https://github.com/admonth1224/ai-agent-team-kit.git
cd ai-agent-team-kit
powershell -ExecutionPolicy Bypass -File .\install.ps1 -TeamFolder "D:\AI팀"
```

설치 스크립트가 하는 일:
1. 준비물 확인
2. AIGIT(에이지트) 설치: 원본 [beyondworks/aigit](https://github.com/beyondworks/aigit)을 Claude Code 플러그인으로 받고, 플러그인 폴더에서 `setup`을 실행해 대화방 서버를 띄웁니다. (2026-12-14 실제 첫 설치와 같은 순서, 약 1분)
3. 패치 적용: Windows 고장 수리 3가지 + 팀장 규칙 문구. 원본은 `*.teamkit-orig`로 백업하고, 패치가 덮어써지지 않게 AIGIT 자동 업데이트를 끕니다.
4. Claude Code·Codex를 대화방에 연결
5. 팀 폴더(`-TeamFolder`)에 규칙 문서와 양식 복사 (이미 있는 파일은 덮어쓰지 않음), MBO 스킬 설치

설치가 끝나면:
```powershell
cd "D:\AI팀"
claude          # CLAUDE.md를 읽고 팀장으로 일을 시작합니다
```
뮤즈·클로드 듀엣·휴대폰 연결은 로그인이 필요해 **사람이 직접** 합니다 → `docs/연결가이드.md` 5~7장.

## 다시 켜기

패치는 AIGIT을 다시 켜야 반영됩니다. PC를 다시 시작하거나, 작업 관리자에서 AIGIT의 node 프로세스를 끄고 시작프로그램 폴더(`shell:startup`)의 `com.aigit.*.vbs`를 다시 실행하세요.

## 되돌리기

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1              # 패치만 원래대로
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1 -RemoveAigit # AIGIT 플러그인도 제거
```
팀 폴더와 대화 기록은 지우지 않습니다.

## 꼭 알아 둘 것

- **AI(Claude Code)에게 설치를 시키면** 플러그인 설치 단계에서 안전장치가 한 번 멈추고 허락을 묻습니다. 직접 확인하고 허락하세요. (첫 설치 때도 그랬습니다.)
- **비밀번호·API 키를 AI에게 주지 마세요.** 이 키트는 어떤 비밀 값도 묻거나 저장하지 않습니다.
- **결제는 어떤 AI도 하지 않습니다(금지).** 발송·게시·삭제는 지정된 한 명만, 방 주인이 확인한 뒤에.
- 패치는 AIGIT **0.6.6** 기준입니다. 다른 판에서는 맞는 곳만 바꾸고 안 맞는 곳은 건너뜁니다 (`node patches/apply.mjs --check`로 미리 확인).
- 피클·닷츠는 2026-12 시험에서 자동 연결이 막히거나 깨어나지 않았습니다. 자세한 사정은 연결 가이드 8장.
- AIGIT 판에 따라 「이 PC의 모든 Claude Code 세션」이 팀장으로 인정됩니다. Claude Code는 본인 것만 띄우세요.

## 출처와 라이선스

- 이 키트: MIT (`LICENSE`)
- AIGIT: © beyondworks, MIT. 이 저장소는 AIGIT 원본을 다시 배포하지 않고, 원본을 설치한 뒤 바꿀 부분만 적용합니다.
- MBO 스킬: [SUNWOONGKYU/mbo-skill](https://github.com/SUNWOONGKYU/mbo-skill) (MIT)을 PR 팀용으로 고친 것.
- 자세한 내용: `NOTICE.md`
