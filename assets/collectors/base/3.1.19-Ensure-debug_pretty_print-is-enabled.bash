#!/usr/bin/env bash
# 3.1.19 Ensure debug_pretty_print is enabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show debug_pretty_print;")
if ! echo "$res" | grep -q "on"; then
    fail debug_pretty_print not set
fi

echo ok debug_pretty_print set
