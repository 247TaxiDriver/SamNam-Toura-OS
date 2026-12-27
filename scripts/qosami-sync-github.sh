#!/usr/bin/env bash
# QOSAMI-TOURA Sync — sort creation, commit with ownership, push to GitHub
# Owner: Sami Slman Toura (247TaxiDriver). Secrets are never committed.
set -e
cd "$HOME/QOSAMI-DEV"
mkdir -p sorted/{identity,chain,wallet,network,docs,patents}
cp -n identity/FINGERPRINT.txt sorted/identity/ 2>/dev/null || true
cp -n chain/qosami_chain.py sorted/chain/ 2>/dev/null || true
cp -n scripts/qosami-watchtower.py sorted/wallet/ 2>/dev/null || true
cp -n QOSAMI-49-PATENTS.md sorted/patents/ 2>/dev/null || true
# hard guard: refuse secrets
if git status --porcelain | grep -qiE '\.(key|seed|pem)$|mnemonic|private'; then
  echo "STOP: secret-looking file staged. Owner review required."; exit 1
fi
git add sorted identity/FINGERPRINT.txt chain scripts QOSAMI-49-PATENTS.md .gitignore 2>/dev/null || true
git -c user.name="Toura-Sami" -c user.email="samitouri@msn.com" commit \
  -m "QOSAMI-TOURA: sorted creation sync" \
  -m "Owner: Sami Slman Toura (247TaxiDriver), 100% ownership. SamNam Toura OS. Verified findings, paths registry for all agents. No secrets." \
  || echo "nothing new to commit"
git log --oneline -3
echo "Push when ready: gh repo create 247TaxiDriver/SamNam-Toura-OS --private --source=. --push"
