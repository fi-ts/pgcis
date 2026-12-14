#!/usr/bin/env bash
# 2.2 Ensure extension directory has appropriate ownership and
# shellcheck disable=SC1091
. k8s.bash

res=$(kexec ls -ld /usr/share/postgresql/$PostgreSQLVersion/extension)
if test -z "$res"; then
    fail no output
fi

if ! echo "$res" | grep -qE "^drwxr-xr-x"; then
    fail extension dir permissions are invalid: $res
fi

echo extension dir permissions are ok
echo $res
