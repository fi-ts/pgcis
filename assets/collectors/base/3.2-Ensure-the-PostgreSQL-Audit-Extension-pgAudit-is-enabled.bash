#!/usr/bin/env bash
# 3.2 Ensure the PostgreSQL Audit Extension pgAudit is enabled
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show shared_preload_libraries;")
if ! echo "$res" | grep -q "pgaudit"; then
    fail shared_preload_libraries does not contain pgaudit
fi

echo ok shared_preload_libraries contains pgaudit
