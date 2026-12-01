#!/usr/bin/env bash
# Igor Jóźwiak

host="localhost"
port="6789"
conf_file="$HOME/.config/server.conf"

if [ -f "$conf_file" ]; then
    IFS= read -r conf_port < "$conf_file"
    conf_port="${conf_port%$'\r'}"
    if [ -n "$conf_port" ]; then
        port="$conf_port"
    fi
fi

send_query() {
    printf '%s\n' "$1" | nc "$host" "$port"
}

case "$1" in
    test1)
        for query in '?' INC INC '?' INC '?'; do
            send_query "$query"
        done
        ;;
    *)
        printf 'Usage: %s test1\n' "$0" >&2
        exit 1
        ;;
esac