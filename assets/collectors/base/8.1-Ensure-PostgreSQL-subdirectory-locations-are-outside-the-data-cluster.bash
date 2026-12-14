#!/usr/bin/env bash
# 8.1 Ensure PostgreSQL subdirectory locations are outside the data cluster
# shellcheck disable=SC1091
# . k8s.bash

# # FIXME: tmp and log dirs could use a separate PVC, although not clear if operator supports this

# # We only check dir permissions here
# kexec id test || kexec useradd -d /tmp test


# res=$(kexec su - test -c "grep called /home/postgres/pgdata/pgroot/pg_log/postgres_backup.log")
# if test -n "$res"; then
#     fail test user was able to access the database directory, permissions are too open.
# fi

# echo ok. test user was unable to access the database directory.

echo "Subdirectory relocation check disabled. The spiloimage only generates one PVC for pgdata, which contains data and logs. Only the unix user 'postgres' is able to access it, no other local unix users are present in the container. See https://github.com/zalando/spilo"
