#!/usr/bin/env bash
# 6.7 Ensure FIPS 140-2 OpenSSL Cryptography Is Used

echo "Check disabled. Fips-Mode is only supported on enterprise grade linux distributions. Spilo is based on opensource Ubuntu, which doesn't support this. See https://github.com/zalando/spilo"
exit $ExitDisabled
