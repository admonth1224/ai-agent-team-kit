#!/usr/bin/env node
// AIGIT 팀 키트 패치 도구
//   node patches/apply.mjs            패치 적용 (먼저 원본을 *.teamkit-orig 로 백업)
//   node patches/apply.mjs --check    바꾸지 않고 적용 가능한지만 확인
//   node patches/apply.mjs --revert   백업한 원본으로 되돌리기
//   --app <폴더>                       AIGIT 프로그램 폴더 (기본: ~/.agenttalk/app)
//
// 규칙: 찾는 문구가 파일에 「정확히 한 번」 있을 때만 바꾼다.
//       이미 바뀐 상태면 건너뛴다. 하나라도 안 맞으면 그 파일은 통째로 건너뛴다.
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const args = process.argv.slice(2)
const flag = (f) => args.includes(f)
const ai = args.indexOf('--app')
const APP = ai >= 0 ? args[ai + 1] : path.join(os.homedir(), '.agenttalk', 'app')
const HOME = path.dirname(APP)
const HERE = path.dirname(fileURLToPath(import.meta.url))
const P = JSON.parse(fs.readFileSync(path.join(HERE, 'aigit-0.6.6.json'), 'utf8'))
const BAK = '.teamkit-orig'

if (!fs.existsSync(APP)) { console.error(`AIGIT 폴더가 없습니다: ${APP}\n먼저 AIGIT을 설치하세요 (README 2단계).`); process.exit(1) }

const ver = (() => { try { return JSON.parse(fs.readFileSync(path.join(APP, 'package.json'), 'utf8')).version } catch { return '?' } })()
if (ver !== P.aigit_version) console.warn(`주의: 설치된 AIGIT은 ${ver}, 패치는 ${P.aigit_version} 기준입니다. 맞지 않는 곳은 건너뜁니다.`)

const stamp = () => new Date().toISOString().replace(/[-:T]/g, '').slice(0, 14)
// 백업을 만든다. 이미 백업이 있으면 지우지 않고 날짜를 붙여 옆으로 옮긴 뒤 새로 만든다.
function backup(fp) {
  if (fs.existsSync(fp + BAK)) fs.renameSync(fp + BAK, `${fp}${BAK}.${stamp()}`)
  fs.copyFileSync(fp, fp + BAK)
}
// 되돌리기: 지금 파일을 *.teamkit-before-revert.<날짜> 로 남기고, 원본 백업으로 덮는다. 원본 백업은 지우지 않고 이름만 바꾼다.
function restore(fp) {
  const ts = stamp()
  if (fs.existsSync(fp)) fs.copyFileSync(fp, `${fp}.teamkit-before-revert.${ts}`)
  fs.copyFileSync(fp + BAK, fp)
  fs.renameSync(fp + BAK, `${fp}${BAK}.used-${ts}`)
}

if (flag('--revert')) {
  let n = 0
  for (const f of Object.keys(P.files)) {
    const fp = path.join(APP, f)
    if (fs.existsSync(fp + BAK)) { restore(fp); console.log('되돌림:', f); n++ }
  }
  const cfg = path.join(HOME, 'config.json')
  if (fs.existsSync(cfg + BAK)) { restore(cfg); console.log('되돌림: config.json (자동 업데이트 설정)') }
  console.log(n ? `\n${n}개 파일을 원래대로 돌렸습니다. AIGIT을 다시 켜야 반영됩니다 (README 「다시 켜기」).` : '되돌릴 백업이 없습니다.')
  process.exit(0)
}

const check = flag('--check')
let ok = 0, skip = 0, done = 0
for (const [f, edits] of Object.entries(P.files)) {
  const fp = path.join(APP, f)
  if (!fs.existsSync(fp)) { console.warn('없음, 건너뜀:', f); skip++; continue }
  const raw = fs.readFileSync(fp, 'utf8')
  const crlf = raw.includes('\r\n')
  let t = raw.replace(/\r\n/g, '\n')
  if (edits.every((e) => t.includes(e.replace))) { console.log('이미 적용됨:', f); done++; continue }
  let bad = null
  for (const e of edits) {
    if (t.includes(e.replace) && !t.includes(e.find)) continue
    const n = t.split(e.find).length - 1
    if (n !== 1) { bad = `찾는 문구가 ${n}번 있음`; break }
    t = t.replace(e.find, () => e.replace)
  }
  if (bad) { console.warn(`맞지 않음, 건너뜀: ${f} (${bad})`); skip++; continue }
  if (check) { console.log('적용 가능:', f); ok++; continue }
  backup(fp)
  fs.writeFileSync(fp, crlf ? t.replace(/\n/g, '\r\n') : t)
  console.log('적용:', f); ok++
}

// 자동 업데이트가 켜져 있으면 패치가 덮어써진다 → 끈다 (백업 후)
const cfg = path.join(HOME, 'config.json')
if (!check && fs.existsSync(cfg)) {
  try {
    const c = JSON.parse(fs.readFileSync(cfg, 'utf8'))
    if (c.autoUpdate !== false) {
      backup(cfg)
      c.autoUpdate = false
      fs.writeFileSync(cfg, JSON.stringify(c, null, 2))
      console.log('자동 업데이트 끔: config.json')
    }
  } catch (e) { console.warn('config.json 을 읽지 못해 자동 업데이트 설정은 그대로 둡니다:', e.message) }
}

console.log(`\n${check ? '적용 가능' : '적용'} ${ok} · 이미 적용 ${done} · 건너뜀 ${skip}`)
if (!check && ok) console.log('AIGIT을 다시 켜야 반영됩니다 (README 「다시 켜기」).')
process.exit(skip && !ok && !done ? 2 : 0)
