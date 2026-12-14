#!/usr/bin/env bash
# 2.1 Ensure the file permissions mask is correct
# shellcheck disable=SC1091
. k8s.bash

res=$(kexec su - postgres -c umask)
if test -z "$res"; then
    fail no output
fi

if test "$res" != "0077"; then
    fail umask "$res" does not match expected umask 0077
fi

echo umask "$res" is good
