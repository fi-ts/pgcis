#!/usr/bin/env bash
# 3.1.20 Ensure log_connections is enabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_connections;")
if ! echo "$res" | grep -q "on"; then
    fail log_connections not set
fi

echo ok log_connections set
