#!/usr/bin/env bash
# 4.3 Ensure excessive administrative privileges are revoked
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "select * from pg_user where usesuper = true and usename not in ('postgres');")
if test -n "$res"; then
    fail some postgres users have excessive permissions
fi

echo ok
