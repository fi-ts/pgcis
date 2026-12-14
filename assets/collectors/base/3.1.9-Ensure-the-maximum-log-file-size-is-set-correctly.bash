#!/usr/bin/env bash
# 3.1.9 Ensure the maximum log file size is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_rotation_size;")
if ! echo "$res" | grep -qE "[0-9MGB]"; then
    fail log_rotation_size not set
fi

echo ok log_rotation_size set

