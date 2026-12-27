#!/usr/bin/env bash
# QOSAMI-TOURA Census — count everything, miss nothing. Owner: Sami Slman Toura
set -u
OUT="$HOME/QOSAMI-DEV/logs/census-$(date +%Y%m%d-%H%M%S).txt"
mkdir -p "$(dirname "$OUT")"
{
echo "=== QOSAMI-TOURA CENSUS $(date -Is) owner=Sami Slman Toura ==="
gh api user --jq '"user=\(.login) followers=\(.followers) following=\(.following) public_repos=\(.public_repos) private_repos=\(.total_private_repos // 0) created=\(.created_at)"'
echo "--- organizations ---"
gh api user/orgs --paginate --jq '.[].login' | tee /tmp/qosami-orgs.txt | nl
echo "org_count=$(wc -l < /tmp/qosami-orgs.txt)"
echo "--- repositories (all, incl. private+forks) ---"
gh api 'user/repos?per_page=100&affiliation=owner' --paginate \
  --jq '.[] | [.full_name, .private, .fork, .language // "-", .stargazers_count, .forks_count, .watchers_count, .size, .open_issues_count] | @tsv' > /tmp/qosami-repos.tsv
awk -F'\t' '{n++; priv+=$2=="true"; fork+=$3=="true"; stars+=$5; forks+=$6; watch+=$7; size+=$8; issues+=$9; lang[$4]++}
END {printf "repos=%d private=%d forks=%d originals=%d stars=%d forks_of_mine=%d watchers=%d size_kb=%d open_issues=%d\n", n, priv, fork, n-fork, stars, forks, watch, size, issues;
for (l in lang) print "lang", l, lang[l]}' /tmp/qosami-repos.tsv | sort -k3 -nr
echo "--- biggest repositories ---"
sort -t$'\t' -k8 -nr /tmp/qosami-repos.tsv | head -15
echo "--- release downloads (originals only) ---"
total=0
while IFS=$'\t' read -r name priv fork rest; do
  [ "$fork" = "true" ] && continue
  d=$(gh api "repos/$name/releases" --jq '[.[].assets[].download_count] | add // 0' 2>/dev/null || echo 0)
  [ "$d" != "0" ] && echo "$name downloads=$d"
  total=$((total + d))
done < /tmp/qosami-repos.tsv
echo "total_release_downloads=$total"
echo "=== END sha256 follows ==="
} | tee "$OUT"
sha256sum "$OUT"
