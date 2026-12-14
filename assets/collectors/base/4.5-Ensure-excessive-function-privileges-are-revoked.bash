#!/usr/bin/env bash
# 4.5 Ensure excessive function privileges are revoked
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "SELECT nspname, proname, proargtypes, prosecdef, rolname, proconfig FROM pg_proc p JOIN pg_namespace n ON p.pronamespace = n.oid JOIN  pg_authid a ON a.oid = p.proowner WHERE proname NOT LIKE 'pgaudit%' AND (prosecdef OR NOT proconfig IS NULL) and prosecdef = true;")

if test -n "$res"; then
    fail found postgres functions using privilege elevation
fi

echo ok
