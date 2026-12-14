#!/usr/bin/env bash
# 7.1 Ensure a replication-only user is created and used for
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "select rolname from pg_roles where rolreplication is true and rolname != 'postgres';")
if ! echo "$res" | grep -q standby; then
    fail no standby user exists
fi

echo ok. standby user exists.
