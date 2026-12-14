#!/usr/bin/env bash
# 1.3 Ensure systemd Service Files Are Enabled
# shellcheck disable=SC1091

echo "Check disabled. Systemd is not installed and not being used in spilo images. Instead sysvinit-utils is being used as init manager."
exit $ExitDisabled
