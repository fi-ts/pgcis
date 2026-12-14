#!/usr/bin/env bash
# 2.4 Ensure Passwords are not stored in the service file
# shellcheck disable=SC1091
. k8s.bash

res=$(find / -name .pg_service.conf -type f -exec cat {} \; 2>/dev/null | grep password)
if test -n "$res"; then
    fail found a password in a .pg_service.conf file: $res
fi

echo "ok, no .pg_service.conf file in use"
