#!/bin/bash
set -e
URL="$1"
if [ -z "$URL" ]; then
    echo "Usage: $0 <github-url>"
    exit 1
fi

NAME=$(basename "$URL" .git)
TARGET="/tmp/audit/$NAME"
REPORT="/tmp/audit/$NAME-report.md"

mkdir -p /tmp/audit
rm -rf "$TARGET"

echo "📦 Cloning $URL"
git clone --depth 30 "$URL" "$TARGET"
cd "$TARGET"

{
echo "# Audit Report: $NAME"
echo "**URL:** $URL"
echo "**Date:** $(date -u +%FT%TZ)"
echo

echo "## Git metadata"
echo '```'
echo "Authors:"
git shortlog -sne --all
echo
echo "Recent commits:"
git log --oneline -20 --all
echo '```'
echo

echo "## File tree (depth 2)"
echo '```'
find . -maxdepth 2 -not -path '*/.git*' -not -path '*/node_modules*' | sort
echo '```'
echo

echo "## OSV-Scanner (known vulnerabilities)"
echo '```'
osv-scanner -r . 2>&1 || true
echo '```'
echo

echo "## GuardDog (heuristic malware detection)"
echo '```'
[ -f package.json ] && guarddog npm verify package.json 2>&1 || echo "no package.json"
[ -f requirements.txt ] && guarddog pypi verify requirements.txt 2>&1 || echo "no requirements.txt"
echo '```'
echo

echo "## Suspicious patterns"
echo '```'
rg -nE 'curl.*\|.*(sh|bash)|eval\s*\(.*(atob|base64)|child_process.*exec|subprocess.*shell=True|__import__\s*\(|setInterval.*fetch' \
  -g '!.git' -g '!node_modules' . 2>/dev/null || echo "none found"
echo '```'
echo

echo "## External URLs (excluding well-known)"
echo '```'
rg -hoE 'https?://[a-zA-Z0-9.-]+' -g '!.git' -g '!node_modules' -g '!package-lock.json' . 2>/dev/null \
  | sort -u \
  | grep -vE '^https?://(www\.)?(npmjs|github|githubusercontent|googleapis|openai|anthropic|python|pypi|nodejs)\.(com|org)' \
  || echo "none"
echo '```'
echo

echo "## Secrets in git history"
echo '```'
trufflehog git "file://$TARGET" --only-verified --no-update 2>&1 | head -50 || true
echo '```'
echo

echo "## Environment variable reads"
echo '```'
rg -n 'process\.env|os\.environ|os\.getenv' -g '*.{js,ts,py}' . 2>/dev/null | head -30 || echo "none"
echo '```'

echo "## package.json scripts (if any)"
if [ -f package.json ]; then
    echo '```json'
    jq '.scripts // {}' package.json 2>/dev/null
    echo '```'
    echo
    echo "### Install hooks check"
    echo '```json'
    jq '.scripts | to_entries | map(select(.key | test("install|prepare|postinstall|preinstall"))) | from_entries' package.json 2>/dev/null
    echo '```'
fi

} > "$REPORT"

echo "✅ Report saved to $REPORT"
echo
cat "$REPORT"
