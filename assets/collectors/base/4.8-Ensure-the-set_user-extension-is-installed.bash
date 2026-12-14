#!/usr/bin/env bash
# 4.8 Ensure the set_user extension is installed
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "select * from pg_extension where extname = 'set_user';")
if test -z "$res"; then
    fail set_user extension not enabled
fi

echo ok
