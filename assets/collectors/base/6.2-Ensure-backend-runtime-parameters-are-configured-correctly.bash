#!/usr/bin/env bash
# 6.2 Ensure backend runtime parameters are configured correctly
# shellcheck disable=SC1091
. k8s.bash

sql="SELECT name, setting FROM pg_settings WHERE (name in ('ignore_system_indexes','jit_debugging_support','jit_profiling_support') AND setting != 'off') OR (name in ('log_connections','log_disconnections') AND setting != 'on') OR (name = 'post_auth_delay' AND setting != '0');"

res=$(sqlexec "$sql")
if test -n "$res"; then
    fail backend runtime parameters deviate from approved defaults
fi

echo "ok. backend runtime parameters are set correctly."
