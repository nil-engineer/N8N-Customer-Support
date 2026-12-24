#!/usr/bin/env bash
# Blocks a commit if a staged file holds a private value or a Gmail address.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
[ -f private-values.txt ] || { echo "private-values.txt is missing" >&2; exit 1; }
values=$(tr -d '\r' < private-values.txt | cut -d= -f1 | grep .)
[ -n "$values" ] || { echo "private-values.txt is empty" >&2; exit 1; }

check() {
  git grep --cached -n -I "$@"
  case $? in
    1) ;;   # nothing found
    *) echo "Commit blocked." >&2; exit 1 ;;
  esac
}
check -F -e "$values"
check -i -E -e '[a-z0-9._%+-]+@gmail\.com'
