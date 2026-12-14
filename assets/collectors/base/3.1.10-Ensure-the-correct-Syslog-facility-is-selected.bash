#!/usr/bin/env bash
# 3.1.10 Ensure the correct Syslog facility is selected

echo "Check disabled. Syslog is not being used inside the postgres kubernetes pod. Logs go to logfiles which are being fetched by fluentbit or directly to STDOUT"
exit $ExitDisabled
