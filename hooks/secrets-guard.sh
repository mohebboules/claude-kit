#!/usr/bin/env bash
# Blocks shell commands that touch secret files or print secrets.
# The Read() deny rules cover Claude's file tools; this covers cat, grep, cp, scripts, etc.
. "$(dirname "$(readlink -f "$0")")/lib.sh"

# Obfuscation we can't check reliably: ANSI-C strings with escapes, brace expansion after a dot.
printf '%s' "$CMD" | grep -Eq -- "\\\$'[^']*\\\\" && block "escaped \$'...' string"
printf '%s' "$CMD" | grep -Eq -- '\$"' && block "\$\"...\" string"
printf '%s' "$CMD" | grep -Eq -- '\.\{' && block "brace expansion may hide a secret file"
# A brace list or range ({a,b} or {a..b}) in a token that also has a dot, e.g. .e{n,}v or x.{pem,key}.
printf '%s' "$CMD" | grep -Eq -- '(^|[[:space:]])[^[:space:]]*\{[^}[:space:]]*(,|\.\.)[^}[:space:]]*\}[^[:space:]]*' \
  && printf '%s' "$CMD" | grep -Eo -- '(^|[[:space:]])[^[:space:]]*\{[^}[:space:]]*(,|\.\.)[^}[:space:]]*\}[^[:space:]]*' | grep -q '\.' \
  && block "brace expansion may hide a secret file"

# Drop quotes and backslashes (".e""nv", .e\nv), then remove example env files, which are fine.
clean=$(printf '%s' "$CMD" | tr -d "\"'\\\\" | sed -E 's/\.env\.(example|sample|template|dist)//g')

pre='(^|[[:space:]/"'"'"'=:<>$])'
post='([[:space:]"'"'"'/;|&)<>]|$)'

printf '%s' "$clean" | grep -Eq -- "${pre}\.env(\.[A-Za-z0-9_.-]+)?${post}" && block "touches a .env file"
printf '%s' "$clean" | grep -Eq -- "[^[:space:]/]\.(pem|p8|p12|pfx|key|keystore|jks)${post}" && block "touches a key file"
# Globs that could expand to a .env file (e.g. .en?, .e*, .[e]nv). Pattern checks can't stop every trick;
# the sandbox is the real fix (see docs/setup-design.md, section 6.4).
printf '%s' "$clean" | grep -Eq -- "${pre}\.(e|en|env)?[*?[]" && block "glob may expand to a .env file"
printf '%s' "$clean" | grep -Eq -- "${pre}\.[*?[]" && block "glob may expand to a hidden secret file"
printf '%s' "$clean" | grep -Eq -- "id_(rsa|ecdsa|ed25519)|\.ssh/|\.aws/credentials|\.netrc|gh/hosts\.yml|com\.vercel\.cli|\.wrangler/|kiroDev/keys" \
  && block "touches a credentials file"

seg_matches '^(printenv|env|set|export\s+-p|declare\s+-x)(\s+-0)?$' && block "dumps environment variables"
seg_matches '^printenv(\s|$)' && block "prints environment variables"
seg_matches '^security\s+(find-generic-password|find-internet-password|dump-keychain|export)' && block "reads the Keychain"
seg_matches '^gh auth token' && block "prints the GitHub token"
seg_matches '^aws\s+(configure\s+(get|export-credentials)|secretsmanager\s+get-secret-value|sts\s+get-session-token)' && block "prints AWS secrets"
seg_matches '^aws\s+ssm\s+get-parameters?(\s.*)?\s--with-decryption' && block "prints AWS secrets"
seg_matches '^vercel\s+env\s+pull' && block "pulls Vercel secrets"
seg_matches '^op\s+(read|inject|item\s+get)' && block "reads 1Password"
printf '%s' "$CMD" | grep -Eq -- '/proc/[^[:space:]]*/environ' && block "reads process environment"

exit 0
