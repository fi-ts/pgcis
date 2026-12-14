#!/usr/bin/env bash
# 8.3 Ensure miscellaneous configuration settings are correct
# shellcheck disable=SC1091
. k8s.bash

kexec id test || kexec useradd -d /tmp test

kexec su - test -c "touch /var/run/postgresql/foo"
if test "$?" -ne 1; then
    fail test user was able to write to /var/run/postgresql.
fi

echo ok. test user was unable to write to /var/run/postgresql.
