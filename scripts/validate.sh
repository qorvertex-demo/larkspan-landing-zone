#!/usr/bin/env bash
# terraform fmt and validate in each root, with no backend and no credentials.
# Uses the hashicorp/terraform image when terraform is not installed. Applies nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
tf() {
  if type -P terraform >/dev/null; then command terraform "$@"
  else docker run --rm -v "$PWD:/w" -w "/w/$DIR" hashicorp/terraform:1.9.8 "$@"; fi
}
tf_in() { DIR="$1"; shift; if type -P terraform >/dev/null; then (cd "$DIR" && terraform "$@"); else tf "$@"; fi; }
for DIR in organization identity; do
  tf_in "$DIR" fmt -check -recursive
  tf_in "$DIR" init -backend=false -input=false >/dev/null
  tf_in "$DIR" validate
  echo "ok  $DIR"
done
