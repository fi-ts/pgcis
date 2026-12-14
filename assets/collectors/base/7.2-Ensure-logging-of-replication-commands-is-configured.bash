#!/usr/bin/env bash
# 7.2 Ensure logging of replication commands is configured
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show log_replication_commands;")
if ! echo "$res" | grep -q "on"; then
    fail log_replication_commands not enabled.
fi

echo ok. log_replication_commands is enabled.
