#!/usr/bin/env bash
# 6.11 Ensure the pgcrypto extension is installed and configured
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "SELECT * FROM pg_available_extensions WHERE name='pgcrypto';")
if test -z "$res"; then
    fail extension pgcrypto not installed
fi

# Note: The test for pgcrypto is  nonsense. Its existence does not say
# anything about  encrypted data at  rest. Therefore we also  test for
# encrypted PVC.

# PVC and StorageClass are set by Makefile or ENV

if [[ "$StorageClass" =~ encrypted|gold ]]; then
    echo "ok. PVC $PVC is encrypted: $StorageClass"
    exit
fi

fail "storage class of PVC $PVC is not encrypted"

