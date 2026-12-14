#!/usr/bin/env bash
# 3.1.5 Ensure the filename pattern for log files is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_filename;")
if ! echo "$res" | grep -q "log"; then
    fail log_filename not set
fi

echo ok log_filename set

