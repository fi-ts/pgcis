#!/usr/bin/env bash
# 1.1 Ensure packages are obtained from authorized repositories

# shellcheck disable=SC1091
. k8s.bash

res=$(kexec grep -r apt.postgresql.org /etc/apt/sources.list.d)

if test -z "$res"; then
    echo FAIL
    exit 1
fi

echo "postgres apt sources:"
echo "$res"

res=$(gpg --show-key /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc)

if test -z "$res"; then
    echo FAIL
    exit 1
fi

echo "Verfied PGP signing key:"
echo "$res"
