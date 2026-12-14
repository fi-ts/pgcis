#!/usr/bin/env bash
# 4.9 Make use of predefined roles
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "select rolname from pg_roles where rolsuper is true and rolname != 'postgres';")
if test -n "$res"; then
    fail other users than postgres have superuser privilege
fi

echo ok
