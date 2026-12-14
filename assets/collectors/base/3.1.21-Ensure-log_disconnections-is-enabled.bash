#!/usr/bin/env bash
# 3.1.21 Ensure log_disconnections is enabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_disconnections;")
if ! echo "$res" | grep -q "on"; then
    fail log_disconnections not set
fi

echo ok log_disconnections set
