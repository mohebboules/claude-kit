#!/usr/bin/env bash
# Runs every guard against sample commands. Usage: tests/guards.sh
# Each case: guard | expected (block|pass) | branch (feat|main) | command
set -u
HOOKS="$(cd "$(dirname "$0")/../hooks" && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
for b in feat main; do
  git init -q -b "$b" "$TMP/$b" && git -C "$TMP/$b" commit -q --allow-empty -m init
done

fail=0; n=0
while IFS='|' read -r guard expect branch cmd; do
  [ -z "$guard" ] || [ "${guard#\#}" != "$guard" ] && continue
  n=$((n+1))
  input=$(jq -n --arg c "$cmd" --arg d "$TMP/$branch" '{tool_input:{command:$c}, cwd:$d}')
  printf '%s' "$input" | "$HOOKS/$guard.sh" >/dev/null 2>&1
  code=$?
  got=pass; [ "$code" -eq 2 ] && got=block
  [ "$code" -ne 0 ] && [ "$code" -ne 2 ] && got="error($code)"
  if [ "$got" != "$expect" ]; then fail=$((fail+1)); echo "FAIL $guard: expected $expect, got $got: $cmd"; fi
done <<'CASES'
# git-guard
git-guard|block|feat|gh pr merge 12 --squash
git-guard|block|feat|gh api -X PUT repos/o/r/pulls/12/merge
git-guard|block|feat|git merge main
git-guard|block|feat|git -C /tmp/x merge main
git-guard|block|feat|git push --force origin feat/x
git-guard|block|feat|git push origin +feat/x
git-guard|block|feat|git push -f
git-guard|block|feat|git push origin main
git-guard|block|feat|git push origin HEAD:main
git-guard|block|feat|git -c core.x=y push origin master
git-guard|block|main|git push
git-guard|block|main|git push -u origin feat/x
git-guard|pass|feat|git push -u origin feat/x
git-guard|pass|feat|git status && git log --oneline -5
git-guard|block|feat|git commit -m "fix: x" --no-verify
git-guard|block|feat|git reset --hard HEAD~1
git-guard|pass|feat|git reset --soft HEAD~1
git-guard|block|feat|git clean -fd
git-guard|block|feat|git branch -D old
git-guard|pass|feat|git branch -d merged-branch
git-guard|block|feat|git checkout -- .
git-guard|block|feat|git restore .
git-guard|pass|feat|git restore src/a.ts
git-guard|pass|feat|git checkout -b feat/new
# commit-msg-guard
commit-msg-guard|block|feat|git commit -m "feat: x" -m "Co-Authored-By: Claude Opus <noreply@anthropic.com>"
commit-msg-guard|block|feat|gh pr create --title x --body "Generated with [Claude Code](https://claude.com/claude-code)"
commit-msg-guard|pass|feat|git commit -m "feat: add claude-kit hooks"
commit-msg-guard|pass|feat|git log --grep Co-Authored-By
# secrets-guard
secrets-guard|block|feat|cat .env
secrets-guard|block|feat|grep -r KEY .env.local
secrets-guard|block|feat|cp .env.example .env
secrets-guard|block|feat|cat apps/api/.env.production
secrets-guard|pass|feat|cat .env.example
secrets-guard|pass|feat|grep -rn "process.env.API_URL" src
secrets-guard|block|feat|openssl x509 -in cert.pem -text
secrets-guard|block|feat|cat AuthKey_ABC.p8
secrets-guard|pass|feat|node -e "console.log(Object.keys(x))"
secrets-guard|block|feat|cat ~/.ssh/id_ed25519
secrets-guard|block|feat|cat ~/.aws/credentials
secrets-guard|block|feat|ls ~/Documents/kiroDev/keys
secrets-guard|block|feat|printenv
secrets-guard|block|feat|env
secrets-guard|pass|feat|env NODE_ENV=test pnpm test
secrets-guard|block|feat|gh auth token
secrets-guard|block|feat|aws secretsmanager get-secret-value --secret-id prod/db
secrets-guard|block|feat|aws ssm get-parameter --name /prod/db --with-decryption
secrets-guard|block|feat|security find-generic-password -s x -w
secrets-guard|pass|feat|pnpm test
# prod-guard
prod-guard|block|feat|vercel
prod-guard|block|feat|vercel --yes
prod-guard|block|feat|npx vercel --prod
prod-guard|block|feat|bunx vercel deploy
prod-guard|block|feat|vercel env pull .env.local
prod-guard|pass|feat|vercel ls
prod-guard|pass|feat|vercel logs my-app.vercel.app
prod-guard|pass|feat|vercel firewall overview
prod-guard|block|feat|pnpm dlx wrangler deploy
prod-guard|block|feat|wrangler secret put API_KEY
prod-guard|pass|feat|wrangler tail
prod-guard|block|feat|wrangler d1 execute db --remote --command "DELETE FROM x"
prod-guard|pass|feat|wrangler d1 execute db --local --command "SELECT 1"
prod-guard|block|feat|aws --profile ro ec2 terminate-instances --instance-ids i-1
prod-guard|block|feat|AWS_PROFILE=ro aws s3 rm s3://b/k
prod-guard|block|feat|aws s3 cp s3://b/k .
prod-guard|pass|feat|aws cloudtrail lookup-events --max-results 50
prod-guard|pass|feat|aws s3 ls
prod-guard|pass|feat|aws ec2 describe-instances
prod-guard|block|feat|gh api -X DELETE repos/o/r/hooks/1
prod-guard|block|feat|gh api repos/o/r/issues -f title=x
prod-guard|block|feat|gh api graphql -f query='mutation { x }'
prod-guard|pass|feat|gh api repos/o/r/pulls/12/comments
prod-guard|pass|feat|gh api orgs/o/audit-log --paginate
prod-guard|pass|feat|gh api graphql -f query="{ viewer { login } }"
prod-guard|pass|feat|gh api -X GET search/issues -f q="repo:o/r is:open"
prod-guard|block|feat|gh workflow run deploy.yml
prod-guard|pass|feat|gh run view 123 --log-failed
prod-guard|block|feat|terraform apply
prod-guard|block|feat|docker push repo/img:1
prod-guard|block|feat|fastlane ios release
# hardening (security review)
prod-guard|block|feat|/usr/local/bin/vercel --prod
prod-guard|block|feat|env -i vercel --prod
prod-guard|block|feat|nohup vercel deploy
prod-guard|block|feat|time npx wrangler deploy
git-guard|block|feat|bash -c "git push origin main"
git-guard|block|feat|sh -c 'gh pr merge 3'
git-guard|block|feat|eval "git merge main"
secrets-guard|block|feat|cat .en?
secrets-guard|block|feat|cat .e*
secrets-guard|block|feat|cat .[e]nv
secrets-guard|pass|feat|find . -name "*.ts"
secrets-guard|pass|feat|git add .
prod-guard|block|feat|gh api repos/o/r/issues -ftitle=x
prod-guard|block|feat|gh api graphql -F query=@q.graphql
prod-guard|block|feat|gh api graphql --input body.json
# round 3 (security review)
prod-guard|block|feat|gh api -X GET repos/o/r; gh api repos/o/r/issues -f title=x
prod-guard|block|feat|gh api graphql -f query="mut""ation { x }"
prod-guard|block|feat|gh api graphql -F q=1
prod-guard|pass|feat|gh api graphql -f query="query { viewer { login } }"
prod-guard|block|feat|timeout 30 vercel --prod
prod-guard|block|feat|sudo -u deploy vercel deploy
prod-guard|block|feat|"vercel" deploy
git-guard|block|main|cd ../other && git push
git-guard|block|feat|git -C ../other push
git-guard|block|feat|git push origin :feat/old
git-guard|block|feat|git --git-dir ../x/.git merge main
git-guard|block|feat|{ git merge main; }
secrets-guard|block|feat|cat ".e""nv"
secrets-guard|block|feat|cat .e\nv
secrets-guard|block|feat|cat .{e,}nv
secrets-guard|block|feat|cat $'\x2eenv'
secrets-guard|pass|feat|echo '{"a":1}' | jq .a
# round 4 (security review)
prod-guard|block|feat|M=$(cat m.graphql); gh api graphql -f query="$M"
prod-guard|block|feat|gh api graphql -f query="query { a }" -f query="mutation { b }"
secrets-guard|block|feat|cat $HOME/.e""nv
secrets-guard|block|feat|cat .e{n,}v
secrets-guard|block|feat|cat x.{pem,key}
secrets-guard|block|feat|cat $'\e'
secrets-guard|pass|feat|jq '{a: .x, b: .y}' data.json
git-guard|block|main|pushd ../other && git push
git-guard|block|feat|GIT_DIR=../x/.git git push
CASES

echo "$((n-fail))/$n passed"
[ "$fail" -eq 0 ]
