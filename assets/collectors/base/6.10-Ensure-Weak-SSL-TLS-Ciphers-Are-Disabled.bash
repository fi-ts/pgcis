#!/usr/bin/env bash
# 6.10 Ensure Weak SSL-TLS Ciphers Are Disabled
# shellcheck disable=SC1091
. k8s.bash


res=$(sqlexec "show ssl_ciphers;")
if test -z "$res"; then
    fail empty result
fi

ciphers=$(echo "$res" | sed 's/:/ /g')

# FIXME: CIS states, only these ciphers are secure:
# - ECDHE-ECDSA-AES256-GCM-SHA384
# - ECDHE-RSA-AES256-GCM-SHA384
# - ECDHE-ECDSA-AES128-GCM-SHA256
# - ECDHE-RSA-AES128-GCM-SHA256
# which is wrong. Others, like ECDHE-ECDSA-CHACHA20-POLY1305 are the defactor standard and considered most secure.
# Therefore, we check against patterns, not whole ciphers.

#approved="ECDHE-ECDSA-AES256-GCM-SHA384|ECDHE-RSA-AES256-GCM-SHA384|ECDHE-ECDSA-AES128-GCM-SHA256|ECDHE-RSA-AES128-GCM-SHA256"
approved="AES128-GCM-SHA256|AES256-GCM-SHA384|CHACHA20-POLY1305"
unsecure=""
failciphers=""

for cipher in $ciphers; do
    if ! echo "$cipher" | grep -q -E "$approved"; then
        unsecure=1
        failciphers="$failciphers $cipher"
    fi
done

if test -n "$unsecure"; then
    fail "unsecure TLS ciphers enabled: $failciphers"
fi

echo "ok. only secure TLS ciphers are enabled: $res"
