#!/bin/bash
# The archive must exist, be private, and hold the six reports.
cd "$(dirname "$0")/.." || exit 1
fail() { echo "FAILED: $1"; exit 1; }
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
./collect.sh "$dir/new folder" >/dev/null || fail "exit code"
archive=$(ls "$dir/new folder"/support-*.tar.gz) || fail "no archive"
[ "$(stat -c %a "$archive")" = 600 ] || fail "the archive is not private"
for file in system network disks hardware services updates errors; do
    tar -tzf "$archive" | grep -q "/$file.txt$" || fail "$file.txt is missing"
done
tar -xzOf "$archive" --wildcards '*/system.txt' | grep -q '^PRETTY_NAME=' || fail "system.txt is empty"
touch "$dir/file"
./collect.sh "$dir/file/x" >/dev/null 2>&1 && fail "error not reported"
echo "passed"
