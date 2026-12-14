#!/usr/bin/env bash
# 7.3 Ensure base backups are configured and functional
# shellcheck disable=SC1091
. k8s.bash

today=$(date +%Y-%m-%d)

res=$(kexec wal-g backup-list | grep "$today")
if test -z "$res"; then
    fail "no backup from today exists. backups: $res"
fi

echo "ok. todays backup exists: $res."
