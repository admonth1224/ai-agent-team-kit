# 팀장(Claude Code)이 Codex에게 지시서를 넘겨 노트북에서 실행시키는 도구.
#   python -I run_codex.py <작업폴더> <지시서.txt> <답파일.txt>
# - 쓰기는 <작업폴더> 안에서만(workspace-write), 네트워크 허용.
# - 네이버 검색 키는 ~/.codex/config.toml 의 [mcp_servers.naver-search-mcp.env] 에서 읽어
#   환경변수로만 넘긴다(파일·출력에 적지 않음). 그 칸이 없으면 키 없이 실행.
# - 실행 기록은 <답파일>.log 에 남는다.
import os, sys, subprocess, tomllib
cfg = tomllib.load(open(os.path.expanduser('~/.codex/config.toml'), 'rb'))
env = os.environ.copy()
try:
    env.update({k: v for k, v in cfg['mcp_servers']['naver-search-mcp']['env'].items() if k.startswith('NAVER_')})
except KeyError:
    pass
work, prompt, out = sys.argv[1], sys.argv[2], sys.argv[3]
cmd = ['codex.cmd' if os.name == 'nt' else 'codex', 'exec', '--skip-git-repo-check', '-C', work, '-s', 'workspace-write',
       '-c', 'sandbox_workspace_write.network_access=true',
       '-c', 'shell_environment_policy.inherit="all"', '-c', 'shell_environment_policy.ignore_default_excludes=true',
       '-o', out, '-']
r = subprocess.run(cmd, input=open(prompt, encoding='utf-8').read(), text=True, encoding='utf-8', env=env, capture_output=True)
open(out + '.log', 'w', encoding='utf-8').write((r.stdout or '')[-20000:] + '\n---stderr---\n' + (r.stderr or '')[-5000:])
print('exit', r.returncode)
