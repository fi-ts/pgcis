#!/usr/bin/env bash
# 8.2 Ensure the backup and restore tool pgBackRest is installed

echo "Check disabled. We are using wal-g, not pgbackrest, which is not deployed in Spilo images. See https://github.com/zalando/spilo"
exit $ExitDisabled
