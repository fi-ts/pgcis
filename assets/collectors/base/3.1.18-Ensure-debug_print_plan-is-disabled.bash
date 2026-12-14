#!/usr/bin/env bash
# 3.1.18 Ensure debug_print_plan is disabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show debug_print_plan;")
if ! echo "$res" | grep -q "off"; then
    fail debug_print_plan not disabled
fi

echo ok debug_print_plan disabled
