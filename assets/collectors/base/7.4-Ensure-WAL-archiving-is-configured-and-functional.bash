#!/usr/bin/env bash
# 7.4 Ensure WAL archiving is configured and functional
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "SELECT name, setting FROM pg_settings WHERE name in ('archive_mode','archive_command','archive_library') AND setting IS NOT NULL AND setting <> 'off' AND setting <> '(disabled)' AND setting <> '';")
if test -z "$res"; then
    fail WAL archiving not enabled
fi

if ! echo "$res" | grep -E "archive_mode.*on"; then
    fail "archive_mode not enabled"
fi

echo "ok. WAL archiving enabled: $res"
