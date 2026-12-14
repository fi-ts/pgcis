#!/usr/bin/env bash
# 5.3 Ensure login via local UNIX Domain Socket is configured

echo "Check disabled. No local unix users beside 'postgres' exist in a spilo image. See https://github.com/zalando/spilo"
exit $ExitDisabled
