#!/usr/bin/env bash
# 4.1 Ensure Interactive Login is Disabled
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "SELECT rolname FROM pg_authid WHERE rolpassword IS NULL AND rolcanlogin;")
if test -n "$res"; then
    fail There are users who can login w/o a password: $res
fi

echo ok, no user can login w/o password.
