#!/usr/bin/env bash
# 6.5 Ensure Superuser Runtime Parameters are Configured

# FIXME: Not clear what to check here.

echo "Check disabled. Postgres settings are configured via die Zalando custom resource, which itself is being maintained by Postgreslet. Even if a user manages to overwrite any such settings, it would be overwritten by the next reconcile run..
exit $ExitDisabled"
