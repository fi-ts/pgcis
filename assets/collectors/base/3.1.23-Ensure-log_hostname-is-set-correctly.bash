#!/usr/bin/env bash
# 3.1.23 Ensure log_hostname is set correctly
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show log_hostname;")
if ! echo "$res" | grep -q "off"; then
    fail log_hostname not disabled
fi

echo ok log_hostname disabled
