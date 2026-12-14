#!/usr/bin/env bash
# 3.1.25 Ensure log_statement is set correctly
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show log_statement;")
if ! echo "$res" | grep -q "ddl"; then
    fail log_statement not set to ddl
fi

echo ok log_statement set to ddl
