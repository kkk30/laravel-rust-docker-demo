#!/bin/sh
set -eu

if [ -z "${APP_KEY:-}" ]; then
    key_file=storage/app/.app-key
    if [ ! -s "$key_file" ]; then
        (umask 077; app key:generate --show > "$key_file")
    fi
    APP_KEY=$(cat "$key_file")
    export APP_KEY
fi

if [ "$#" -eq 0 ]; then
    app migrate --force --no-interaction
fi
exec app "$@"
