#!/usr/bin/env bash
# 3.1.7 Ensure log_truncate_on_rotation is enabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_truncate_on_rotation;")
if ! echo "$res" | grep -q "on"; then
    fail log_truncate_on_rotation not set
fi

echo ok log_truncate_on_rotation set

