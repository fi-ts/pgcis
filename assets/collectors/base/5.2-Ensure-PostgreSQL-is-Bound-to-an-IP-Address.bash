#!/usr/bin/env bash
# 5.2 Ensure PostgreSQL is Bound to an IP Address

echo "Check disabled. Database runs inside a kubernetes pod. Ip address assignment happens outside on kubernetes level and is being managed by postgreslet. See https://github.com/fi-ts/postgreslet."

exit $ExitDisabled
