#!/usr/bin/env bash
# 2.3 Disable PostgreSQL Command History
# shellcheck disable=SC1091

echo "Check disabled. psql is not being used by humans inside kubernetes pods. If anyone uses 'kubectl exec' to get into a pod and executes psql in there, we'll get an audit log entry."
exit $ExitDisabled
