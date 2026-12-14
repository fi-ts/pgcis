#!/usr/bin/env bash
# 1.7 Verify that the PGPASSWORD Environment Variable is not

echo "Check disabled. PGPASSWORD is set in env, which is required in a kubernetes postgres pod"
exit $ExitDisabled
