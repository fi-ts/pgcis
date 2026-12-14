#!/usr/bin/env bash
# 3.1.15 Ensure the correct SQL statements generating errors are
# shellcheck disable=SC1091
. k8s.bash



res=$(sqlexec "show log_min_error_statement;")
if ! echo "$res" | grep -qE "warning|error|log|debug|fatal|panic|notice|info"; then
    fail log_min_error_statement not set
fi

echo ok log_min_error_statement set

