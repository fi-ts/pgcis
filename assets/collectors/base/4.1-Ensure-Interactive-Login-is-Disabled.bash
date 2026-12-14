#!/usr/bin/env bash
# 4.1 Ensure Interactive Login is Disabled
# shellcheck disable=SC1091
. k8s.bash

res=$(kexec grep postgres /etc/shadow | cut -d: -f1-2)
if ! echo "$res" | grep -q "\!"; then
    fail "postgres user is able to login: $res"
fi

echo ok postgres user cannot login
