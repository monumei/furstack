#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid
git init -q --bare -b main "$tmp/remote"
git init -q -b main "$tmp/seed"
cp handoff "$tmp/seed/"
cd "$tmp/seed"
echo unassigned > OWNER
echo start > HANDOFF.md
git add OWNER HANDOFF.md handoff
git commit -qm seed
git push -q "$tmp/remote" main
cd "$tmp"
for id in duet grok dots; do git clone -q remote "$id"; done
cd duet
echo start | ./handoff pass unassigned duet "$(git rev-parse HEAD)"
old=$(git rev-parse HEAD)
for pair in 'duet grok' 'grok dots' 'dots duet'; do
  set -- $pair
  cd "$tmp/$1"
  ./handoff read "$1" > "$tmp/read"
  if ./handoff read "$2" >/dev/null 2>&1; then exit 1; fi
  revision=$(git rev-parse HEAD)
  if echo wrong | ./handoff pass "$2" "$1" "$revision" 2>/dev/null; then exit 1; fi
  { cat HANDOFF.md; echo "$1"; } | ./handoff pass "$1" "$2" "$revision"
done
cd "$tmp/duet"
if echo stale | ./handoff pass duet grok "$old" 2>/dev/null; then exit 1; fi
./handoff read duet
printf 'start\nduet\ngrok\ndots\n' | cmp - HANDOFF.md
cmp HANDOFF.md inbox/duet.md
test "$(wc -l < history.md)" -eq 4
test -z "$(git status --porcelain)"
