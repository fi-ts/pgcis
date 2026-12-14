#!/usr/bin/env bash
# 1.4 Ensure Data Cluster Initialized Successfully
# shellcheck disable=SC1091
. k8s.bash

# We deviate  from the CIS  guideline here by accepting  drwx--S--- as
# well. This sometimes happens during FSGroupChange and doesn't affect
# the access  level to that  directory as the  rwx fields are  not set
# anyways. So while the SGID bit in such cases doesn't make much sense
# it nevertheless causes no harm at all.

res=$(kexec ls -ld /home/postgres/pgdata/pgroot/data)
if ! echo "$res" | grep -qE "drwx--(S|-)---"; then
    fail "data directory permissions are too wide: $res"
fi

echo "data directory permissions ok: $res"
    


