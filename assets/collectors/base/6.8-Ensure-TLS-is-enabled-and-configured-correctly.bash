#!/usr/bin/env bash
# 6.8 Ensure TLS is enabled and configured correctly
# shellcheck disable=SC1091
. k8s.bash

# Note: we do NOT make any runtime checks here, as we audit against an
# empty and unused database w/o running user sessions.

res=$(sqlexec "show ssl;")
if ! echo "$res" | grep -q "on"; then
    fail "ssl not enabled: $res"
fi

echo "ok. ssl enabled."

res=$(kexec grep -E "^hostnossl.*reject" /home/postgres/pgdata/pgroot/data/pg_hba.conf)
if test -z "$res"; then
    fail non ssl logins allowed
fi

echo "ok. non ssl logins disabled."
