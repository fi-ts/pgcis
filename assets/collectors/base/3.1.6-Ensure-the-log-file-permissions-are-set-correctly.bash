#!/usr/bin/env bash
# 3.1.6 Ensure the log file permissions are set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_file_mode;")
if ! echo "$res" | grep -q "0600"; then
    fail log_file_mode not set
fi

echo ok log_file_mode set

