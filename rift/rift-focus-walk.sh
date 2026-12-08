#!/bin/bash

set -x

case "$1" in
    up)
        dir="up"
        ;;
    down)
        dir="down"
        ;;
    *)
        echo "Loop through rift windows in all modes"
        echo "Usage: $0 up|down"
        exit 1
        ;;
esac

mode="$(rift-cli query layout | jq -r .mode)"

if [[ "$mode" = "master_stack" ]]; then
    if [[ "$dir" = "up" ]]; then
        arg="prev"
    else
        arg="next"
    fi

    rift-cli execute window "$arg"
else
    if [[ "$dir" = "up" ]]; then
        arg="up"
    else
        arg="down"
    fi
    rift-cli execute window focus "$arg"
fi
