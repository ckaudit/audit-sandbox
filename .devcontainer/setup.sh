#!/bin/bash
set -e

echo "🔧 Installing audit tools..."

# OSV-Scanner (Go binary)
curl -L https://github.com/google/osv-scanner/releases/download/v2.0.0/osv-scanner_linux_amd64 \
  -o /tmp/osv-scanner
sudo install -m 755 /tmp/osv-scanner /usr/local/bin/osv-scanner

# Python tools via pipx
python3 -m pip install --user pipx
python3 -m pipx ensurepath
export PATH="$HOME/.local/bin:$PATH"
pipx install guarddog
pipx install pip-audit

# trufflehog for secret scanning
curl -sSfL https://raw.githubusercontent.com/trufflesecurity/trufflehog/main/scripts/install.sh \
  | sudo sh -s -- -b /usr/local/bin

# ripgrep (比 grep 快很多)
sudo apt-get update -qq && sudo apt-get install -y -qq ripgrep jq

# 重要：登出 gh，避免小號 token 被 leak
gh auth logout --hostname github.com 2>/dev/null || true

echo "✅ Audit tools ready"
echo "Usage: ./audit.sh <github-url>"
