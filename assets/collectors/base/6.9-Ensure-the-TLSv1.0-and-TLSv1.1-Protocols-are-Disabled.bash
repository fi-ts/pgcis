#!/usr/bin/env bash
# 6.9 Ensure the TLSv1.0 and TLSv1.1 Protocols are Disabled
# shellcheck disable=SC1091
. k8s.bash

res=$(sqlexec "show ssl_min_protocol_version;")
if ! echo "$res" | grep -qE "TLSv1.2|TLSv1.3"; then
    fail "min ssl protocol version shall be TLSv1.2 or TLSv1.3, found: $res"
fi

echo "ok. min ssl protocol version is: $res"
