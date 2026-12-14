#!/usr/bin/env bash
# 3.1.26 Ensure log_timezone is set correctly
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show log_timezone;")
if ! echo "$res" | grep -q "/"; then
    fail log_timezone not set
fi

echo ok log_timezone set
