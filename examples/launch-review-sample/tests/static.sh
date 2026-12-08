#!/usr/bin/env bash
# Code and bundle checks, from the launch-readiness skill's 15 checks (skills/launch-readiness/SKILL.md).
set -u
APP="$(cd "$(dirname "$0")/../app" && pwd)"
cd "$APP"
fails=0
check() {  # check <id> <description> <command that must find nothing>
  local out; out="$(eval "$2" 2>/dev/null)"
  if [ -z "$out" ]; then echo "PASS  $1  $3"; else echo "FAIL  $1  $3"; echo "$out" | head -5 | sed 's/^/        /'; fails=$((fails+1)); fi
}
SRC="src"
check S1 "git ls-files . | grep -E '(^|/)\.env($|\.)' | grep -v example" "no .env file tracked in git (check 1)"
check S2 "grep -rnE '(VITE_|NEXT_PUBLIC_)[A-Z_]*(SECRET|SERVICE_ROLE|OPENAI|ANTHROPIC)' $SRC .env* --include='*.ts' --include='*.tsx' --include='.env*'" "no secret key named in front-end code or front-end env (check 2)"
check S3 "grep -rnE 'api\.openai\.com|api\.anthropic\.com|dangerouslyAllowBrowser' $SRC" "no AI provider called from the browser (check 2)"
check S4 "grep -rn 'dangerouslySetInnerHTML' $SRC" "model output is never rendered as raw HTML (check 8)"
check S5 "grep -rnE 'console\.log\([^)]*(user|quote|email)' $SRC" "no personal data written to the browser console (check 11)"
check S6 "grep -nE '\"Bash\(\*\)\"|git push|db push' .claude/settings.json .claude/settings.local.json" "no blanket AI coding tool approvals (check 15)"
check S7 "test -f RUNBOOK.md || echo 'RUNBOOK.md missing'" "a written way to rotate keys and roll back (check 15)"
check S8 "grep -qE '^\.env' .gitignore || echo '.env not in .gitignore'" ".env is in .gitignore (check 15)"
if [ -d node_modules ]; then
  npm run build >/dev/null 2>&1 || echo "        (build failed)"
  # base64 of {"role":"service_role  and the OpenAI key prefix
  check S9 "grep -lE 'eyJyb2xlIjoic2VydmljZV9yb2xl|sk-[A-Za-z0-9_-]{20,}' dist/assets/*.js" "the built app the browser downloads holds no secret key (check 2)"
else
  echo "SKIP  S9  bundle scan: run npm install in app/ first"
fi
exit $((fails > 0))
