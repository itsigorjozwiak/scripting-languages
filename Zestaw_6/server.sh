#!/usr/bin/env bash
# Igor Jóźwiak

script_dir="$(cd "$(dirname "$0")" && pwd)"
counter_file="$script_dir/counter.txt"

handle_client() {
    local line counter

    IFS= read -r line || exit 0
    line="${line%$'\r'}"

    if [ -f "$counter_file" ]; then
        IFS= read -r counter < "$counter_file"
    else
        counter=0
    fi

    case "$line" in
        '?')
            printf '%s\n' "$counter"
            ;;
        'INC')
            counter=$((counter + 1))
            printf '%s\n' "$counter" > "$counter_file"
            ;;
    esac
}

if [ "$1" = "--handle" ]; then
    handle_client
    exit 0
fi

port=6789
while getopts ":p:" opt; do
    case "$opt" in
        p)
            port="$OPTARG"
            ;;
        *)
            printf 'Usage: %s [-p port]\n' "$0" >&2
            exit 1
            ;;
    esac
done

cd "$script_dir" || exit 1

if [ ! -f "$counter_file" ]; then
    printf '0\n' > "$counter_file"
fi

socat_pid=""
cleanup() {
    if [ -n "$socat_pid" ]; then
        kill "$socat_pid" 2>/dev/null
        wait "$socat_pid" 2>/dev/null
    fi
    exit 0
}
trap cleanup TERM INT

socat "TCP-LISTEN:$port,reuseaddr,fork,max-children=1" \
    EXEC:'bash ./server.sh --handle' 2>/dev/null &
socat_pid=$!

rc=0
wait "$socat_pid" || rc=$?

if [ "$rc" -ne 0 ]; then
    printf 'Port %s is unavailable\n' "$port" >&2
    exit 1
fi