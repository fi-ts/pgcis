# -*-sh-*-

# $master is set by Makefile

kexec() {
    local pod
    pod="$master"

    if test "$USEREPLICA" = "1"; then
        pod="$replica"
    fi
    
    if test -z "$pod"; then
        >&2 echo "no pod defined (<$master> <$replica>)"
        exit 1
    fi

    kubectl exec -c postgres -t "$pod" -- "$@"
}

sqlexec() {
    local sql

    sql=$*

    kexec psql -t -Upostgres -c "$sql"
}

fail() {
    >&2 echo "FAIL: $*"
    exit 1
}
