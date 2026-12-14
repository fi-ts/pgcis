#!/usr/bin/env bash
# 5.5 Ensure per-account connection limits are used

echo "Check disabled. Users are created by Zalando Postgres Operator. One can submit certain flags but there's no flag for role specific connection limits available. The operator only accepts the following options: superuser, inherit, login, nologin, createrole, createdb, replication, bypassrls. See https://github.com/zalando/postgres-operator/blob/master/docs/user.md"


exit $ExitDisabled
