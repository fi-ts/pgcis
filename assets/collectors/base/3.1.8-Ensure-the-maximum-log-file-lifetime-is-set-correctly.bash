#!/usr/bin/env bash
# 3.1.8 Ensure the maximum log file lifetime is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_rotation_age;")
if ! echo "$res" | grep -qE "[0-9hd]"; then
    fail log_rotation_age not set
fi

echo ok log_rotation_age set

