#!/usr/bin/env bash
# 3.1.12 Ensure Syslog messages are not lost due to size

echo "Check disabled. Syslog is not being used inside the postgres kubernetes pod. Logs go to logfiles which are being fetched by fluentbit or directly to STDOUT"

exit $ExitDisabled
