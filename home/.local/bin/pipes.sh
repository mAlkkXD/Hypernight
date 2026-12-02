#!/usr/bin/env bash
# pipes.sh con la paleta recoloreada al accent del tema.
set -u

term-accent apply
term-accent watch &
watcher=$!
cleanup() { kill "$watcher" 2>/dev/null; term-accent restore; }
trap cleanup EXIT
trap 'exit 130' INT TERM

/usr/bin/pipes.sh "$@"
