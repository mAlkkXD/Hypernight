#!/usr/bin/env bash
# pipes.sh con la paleta recoloreada al accent del tema.
set -u

term-accent apply
cleanup() { term-accent restore; }
trap cleanup EXIT
trap 'exit 130' INT TERM

/usr/bin/pipes.sh "$@"
