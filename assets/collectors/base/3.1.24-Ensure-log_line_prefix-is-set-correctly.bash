#!/usr/bin/env bash
# 3.1.24 Ensure log_line_prefix is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_line_prefix;")
if ! echo "$res" | grep -qE "[%audrhbpPtmnQieclsvxq]"; then
    fail log_line_prefix not set
fi

echo ok log_line_prefix set
