#!/usr/bin/env bash
# 3.1.4 Ensure the log file destination directory is set correctly
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show log_directory;")
if ! echo "$res" | grep -q "pg_log"; then
    fail log_directory not set
fi

echo ok log_directory set

