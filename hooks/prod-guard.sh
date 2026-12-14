#!/usr/bin/env bash
# Blocks writes to production systems. Read-only credentials are the main control; this is the second layer.
. "$(dirname "$(readlink -f "$0")")/lib.sh"

# Vercel: bare `vercel` (with only flags) deploys.
seg_matches '^vercel(\s+-[^[:space:]]+)*$' && block "bare vercel deploys"
seg_matches '^vercel\s.*--prod' && block "production deploy"
seg_matches '^vercel\s+(deploy|redeploy|promote|rollback|env|remove|rm|alias|bisect)(\s|$)' && block "Vercel write"
seg_matches '^vercel\s+(domains|dns|certs|project|integration|teams|blob)\s+(add|rm|remove|move|transfer|import|issue|invite|put|del|copy)(\s|$)' && block "Vercel write"

# Cloudflare
seg_matches '^wrangler\s+(deploy|publish|delete|secret|rollback|triggers\s+deploy)(\s|$)' && block "Cloudflare write"
seg_matches '^wrangler\s+(versions|deployments)\s+(deploy|rollback)' && block "Cloudflare write"
seg_matches '^wrangler\s+(kv|kv:key|kv:namespace|kv:bulk|r2|queues|pages|dispatch-namespace)\s.*(put|delete|create|deploy|publish)' && block "Cloudflare write"
seg_matches '^wrangler\s+d1\s.*--remote' && block "remote D1 write"

# AWS: any mutating verb, plus S3 transfers and Lambda invokes.
verbs='create|delete|put|update|modify|terminate|stop|start|run|reboot|attach|detach|associate|disassociate|authorize|revoke|enable|disable|register|deregister|import|restore|reset|set|add|remove|tag|untag|invoke|send|publish|rotate|cancel|copy|apply|replace|upload|change|accept|reject|allocate|release|assign|unassign|purchase|request|batch|execute|deploy|promote|reboot|resize|restart|suspend|resume'
seg_matches "^aws(\s.*)?\s(${verbs})-[a-z]" && block "AWS write"
seg_matches '^aws(\s.*)?\ss3\s+(cp|mv|rm|sync|rb|mb|presign)(\s|$)' && block "S3 transfer or write"
seg_matches '^aws(\s.*)?\s(lambda\s+invoke|configure\s+set|deploy\s)' && block "AWS write"

# GitHub: API writes, workflow runs, releases, auth and keys.
# Checked one command at a time, so a GET in one command can't excuse a write in another.
check_gh_api() {
  local s="$1"
  printf '%s' "$s" | grep -Eq '^gh\s+api(\s|$)' || return 0
  printf '%s' "$s" | grep -Eq '\s(-X|--method)[[:space:]=]*(POST|PUT|PATCH|DELETE|post|put|patch|delete)' && block "GitHub API write"
  if printf '%s' "$s" | grep -Eq '^gh\s+api\s+graphql'; then
    # Fail closed: allow only an inline query (query=... or query={...}) with no file/stdin input and no mutation.
    printf '%s' "$s" | grep -Eiq 'mutation|--input|=@|\$' && block "GitHub GraphQL call may be a mutation"
    printf '%s' "$s" | grep -Eq '\s(-f|-F|--field|--raw-field)\s*query=(query[[:space:]{(]|\{)' || block "GitHub GraphQL call without an inline read query"
  elif ! printf '%s' "$s" | grep -Eq '\s(-X|--method)[[:space:]=]*(GET|get)'; then
    printf '%s' "$s" | grep -Eq '\s(-[fF]|--field|--raw-field|--input)' && block "GitHub API write (fields imply POST)"
  fi
  return 0
}
each_seg check_gh_api
# Also check the raw text, so a mutation built in another command still counts.
if seg_matches '^gh\s+api\s+graphql'; then
  printf '%s' "$CMD" | grep -Eiq -- 'mutation|--input|=@|\$|`' && block "GitHub GraphQL call may be a mutation"
  [ "$(printf '%s' "$CMD" | grep -Eo -- 'query=' | wc -l)" -le 1 ] || block "more than one GraphQL query field"
fi
seg_matches '^gh\s+(workflow\s+(run|enable|disable)|run\s+(rerun|cancel|delete)|release\s+(create|edit|upload|delete))(\s|$)' && block "GitHub write"
seg_matches '^gh\s+(auth\s+(logout|refresh|setup-git|switch)|ssh-key\s+(add|delete)|gpg-key\s+(add|delete)|repo\s+(archive|rename|deploy-key|create|fork))(\s|$)' && block "GitHub account or repo change"

# Infra, containers, app stores
seg_matches '^(terraform|tofu)\s+(apply|destroy|import|taint|state\s+(rm|mv|push))' && block "infra change"
seg_matches '^(cdk|npx cdk)\s+(deploy|destroy)|^(serverless|sls|sst)\s+(deploy|remove)|^pulumi\s+(up|destroy)' && block "infra change"
seg_matches '^firebase\s+deploy|^docker\s+push|^eas\s+(submit|update)' && block "deploy or publish"
seg_matches '^fastlane\s.*(release|deliver|pilot|supply|upload|beta|production)' && block "app store upload"

exit 0
