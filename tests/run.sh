#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid
git init -q --bare -b main "$tmp/remote"
git init -q -b main "$tmp/seed"
cp handoff turn "$tmp/seed/"
cd "$tmp/seed"
echo duet > OWNER
echo initial > HANDOFF.md
echo 'check the parser' > KNOWLEDGE.md
git add .
git commit -qm seed
git push -q "$tmp/remote" main
cd "$tmp"
for clone in one two; do git clone -q remote "$clone"; done

# Both contenders share a Git identity. Only one may start the worker.
race() {
  cd "$1"
  ./turn duet dots grok sh -c '
    grep -q "check the parser" || exit 3
    echo started >> ../starts
    echo "quota reached before edits"
    exit 42
  '
}
(race one) & first=$!
(race two) & second=$!
wins=0
if wait "$first"; then wins=$((wins+1)); fi
if wait "$second"; then wins=$((wins+1)); fi
test "$wins" = 1
test "$(cat starts)" = started

git clone -q remote fresh
cd fresh
test "$(cat OWNER)" = grok
test "$(cat HANDOFF.md)" = 'quota reached before edits'
test ! -e RUN
if ./turn grok dots duet sh -c 'echo incomplete; exit 7'; then exit 1; fi
test -s RUN
if ./turn grok dots duet touch ../duplicate; then exit 1; fi
test ! -e ../duplicate
test "$(cat HANDOFF.md)" = 'quota reached before edits'
git clone -q ../remote ../recovery
cd ../recovery
./handoff read grok
echo 'checked for side effects' | ./handoff pass grok grok "$(git rev-parse HEAD)"
./turn grok dots duet sh -c 'grep -q "checked for side effects" && echo verified'
test "$(cat OWNER)" = dots
test "$(cat HANDOFF.md)" = verified
test ! -e RUN
if ./turn dots duet grok sh -c 'exit 42'; then exit 1; fi
test -s RUN
test "$(cat OWNER)" = dots
test "$(cat HANDOFF.md)" = verified
