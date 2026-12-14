#!/usr/bin/env bash
# 3.1.16 Ensure debug_print_parse is disabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show debug_print_parse;")
if ! echo "$res" | grep -q "off"; then
    fail debug_print_parse not disabled
fi

echo ok debug_print_parse disabled

