#!/usr/bin/env bash
# 7.5 Ensure streaming replication parameters are configured
# shellcheck disable=SC1091
. k8s.bash

USEREPLICA=1 # required by KubePipe and func sqlexec

res=$(sqlexec "show primary_conninfo;")
if test -z "$res"; then
    fail could not retrieve primary_conninfo
fi

if [[ $res =~ sslmode=(require|prefer) ]]; then
    echo "ok $res"
else
    fail "sslmode not enabled in primary_conninfo: $res"
fi

echo

res=$(sqlexec "select rolname from pg_roles where rolreplication is true and rolname = 'standby';")
if ! echo "$res" | grep -q "standby"; then
    fail "user standby has not rolreplication"
fi

echo "ok user standby has rolreplication"
