#!/usr/bin/env bash
# 3.1.17 Ensure debug_print_rewritten is disabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show debug_print_rewritten;")
if ! echo "$res" | grep -q "off"; then
    fail debug_print_rewritten not disabled
fi

echo ok debug_print_rewritten disabled
