#!/usr/bin/env bash
# 3.1.3 Ensure the logging collector is enabled
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show logging_collector;")
if ! echo "$res" | grep -q "on"; then
    fail logging_collector not enabled
fi

echo ok logging_collector disabled

