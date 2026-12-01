#!/usr/bin/env bash
# Igor Jóźwiak

script_dir="$(cd "$(dirname "$0")" && pwd)"
pid_file="$script_dir/server.pid"

get_running_pid() {
    if [ ! -f "$pid_file" ]; then
        return 1
    fi

    local pid
    IFS= read -r pid < "$pid_file"
    if [ -z "$pid" ]; then
        rm -f "$pid_file"
        return 1
    fi

    if kill -0 "$pid" 2>/dev/null; then
        printf '%s\n' "$pid"
        return 0
    else
        rm -f "$pid_file"
        return 1
    fi
}

resolve_port() {
    local arg_port="$1"
    local conf_file="$HOME/.config/server.conf"
    local port="6789"

    if [ -n "$arg_port" ]; then
        port="$arg_port"
    elif [ -f "$conf_file" ]; then
        IFS= read -r port < "$conf_file"
        port="${port%$'\r'}"
        if [ -z "$port" ]; then
            port="6789"
        fi
    fi

    printf '%s\n' "$port"
}

do_start() {
    local arg_port="$1"

    if get_running_pid >/dev/null; then
        return 0
    fi

    local port
    port="$(resolve_port "$arg_port")"

    "$script_dir/server.sh" -p "$port" </dev/null >/dev/null &
    local pid=$!
    printf '%s\n' "$pid" > "$pid_file"

    sleep 0.1
    if ! kill -0 "$pid" 2>/dev/null; then
        rm -f "$pid_file"
        return 1
    fi

    return 0
}

do_stop() {
    local pid
    pid="$(get_running_pid)" || return 0

    kill "$pid" 2>/dev/null

    local i=0
    while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 20 ]; do
        sleep 0.05
        i=$((i + 1))
    done

    rm -f "$pid_file"
    return 0
}

do_status() {
    local pid
    if pid="$(get_running_pid)"; then
        printf '%s\n' "$pid"
    fi
}

case "$1" in
    start)
        do_start "$2"
        ;;
    stop)
        do_stop
        ;;
    restart)
        do_stop
        do_start "$2"
        ;;
    status)
        do_status
        ;;
    *)
        printf 'Usage: %s {start [PORT]|stop|restart [PORT]|status}\n' "$0" >&2
        exit 1
        ;;
esac