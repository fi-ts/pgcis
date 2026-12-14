#!/usr/bin/env bash
# 1.5 Ensure the Latest Security Patches are Applied
# shellcheck disable=SC1091
. k8s.bash


have=$(kexec /usr/lib/postgresql/$PostgreSQLVersion/bin/postgres --version | cut -d' ' -f5)
if test -z "$have"; then
    fail no version found
fi

kexec apt update > /dev/null 2>&1

should=$(kexec apt search ^postgresql-17$ | grep amd64 | cut -d' ' -f2)
if test -z "$should"; then
    fail apt search didnt return a version
fi

if test "$should" != "${have/)/}"; then
    fail have "${have/)/}" installed, latest available is "$should"
fi

echo have "${have/)/}" installed which matches latest available "$should"
