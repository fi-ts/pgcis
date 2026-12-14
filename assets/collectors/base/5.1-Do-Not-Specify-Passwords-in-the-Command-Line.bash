#!/usr/bin/env bash
# 5.1 Do Not Specify Passwords in the Command Line

echo "Check disabled. No interactive psql or any other sql session runs on a kubernetes postgres pod. If anyone uses 'kubectl exec' to get into a pod and executes psql in there, we'll get an audit log entry."
exit $ExitDisabled
