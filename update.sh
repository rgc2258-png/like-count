#!/usr/bin/env bash
# Writes the game's public like count into likes.txt and saves it when it changed. No key or password is needed.
set -euo pipefail
UNIVERSE=10790044729
answer="${VOTES_ANSWER:-$(curl -sS --fail --retry 3 --max-time 30 "https://games.roblox.com/v1/games/votes?universeIds=$UNIVERSE")}"
likes=$(python3 -c '
import json, sys
row = json.loads(sys.argv[1])["data"][0]
n = row["upVotes"]
assert row["id"] == int(sys.argv[2]) and type(n) is int and n >= 0, "strange answer"
print(n)' "$answer" "$UNIVERSE" | tr -d '\r')
old=$(cat likes.txt 2>/dev/null || true)
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
if [ "$likes" != "$old" ]; then
	printf '%s' "$likes" > likes.txt
	git add likes.txt
	git commit -q -m "Likes: $likes"
elif [ $(( $(date +%s) - $(git log -1 --format=%ct) )) -gt $((30 * 86400)) ]; then
	git commit -q --allow-empty -m "Still running" # GitHub switches a schedule off after 60 days without a change
else
	echo "Still $likes"
	exit 0
fi
git push -q
echo "Likes: ${old:-none} -> $likes"
