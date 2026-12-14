#!/usr/bin/env bash
# 5.4 Ensure login via host TCP-IP Socket is configured correctly
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "SELECT * FROM pg_hba_file_rules where type != 'local' and auth_method in ('trust', 'password', 'ident');")
if test -n "$res"; then
    fail remote users can login using either trust,password,ident
fi

echo ok
