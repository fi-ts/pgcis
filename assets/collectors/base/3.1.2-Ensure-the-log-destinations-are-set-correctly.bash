#!/usr/bin/env bash
# 3.1.2 Ensure the log destinations are set correctly
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show log_destination;")
if test -z "$res"; then
    fail no output
fi

if ! echo "$res" | grep -q "csvlog"; then
    fail csvlog not configured
fi

echo ok csvlog configured

