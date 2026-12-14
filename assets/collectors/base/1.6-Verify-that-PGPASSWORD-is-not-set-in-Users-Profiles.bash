#!/usr/bin/env bash
# 1.6 Verify that PGPASSWORD is not set in Users Profiles

echo "Check disabled. PGPASSWORD is set in env, which is a requirement in a kubernetes postgres pod. See https://github.com/zalando/spilo"
exit $ExitDisabled
