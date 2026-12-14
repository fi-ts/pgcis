#!/usr/bin/env bash
# 3.1.14 Ensure the correct messages are written to the server log
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_min_messages;")
if ! echo "$res" | grep -qE "warning|error|log|debug|fatal|panic|notice|info"; then
    fail log_min_messages not set
fi

echo ok log_min_messages set

