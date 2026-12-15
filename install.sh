#!/usr/bin/env bash
# Install or remove fooyin-size for the current user.
#   ./install.sh            install
#   ./install.sh --remove   remove
# Either way it applies the next time fooyin starts.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
bin="$HOME/.local/bin/fooyin"

if [[ "${1:-}" == "--remove" ]]; then
  [[ -L "$bin" ]] && rm -f "$bin"
  echo "Removed."
  exit 0
fi

if [[ -e "$bin" && ! -L "$bin" ]]; then
  echo "$bin exists and is not a link; not replacing it." >&2
  exit 1
fi
mkdir -p "$(dirname "$bin")"
ln -sfn "$here/bin/fooyin" "$bin"
echo "Installed. Factor: $("$bin" --scale-factor)"
