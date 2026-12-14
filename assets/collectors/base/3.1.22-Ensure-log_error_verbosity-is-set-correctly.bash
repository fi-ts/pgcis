#!/usr/bin/env bash
# 3.1.22 Ensure log_error_verbosity is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_error_verbosity;")
if ! echo "$res" | grep -qE "terse|default|verbose"; then
    fail log_error_verbosity not set
fi

echo ok log_error_verbosity set
