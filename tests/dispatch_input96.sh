#!/usr/bin/env bash
set -euo pipefail
exec bash "$(dirname "$0")/registry96.sh" "${1:-build}" touch
