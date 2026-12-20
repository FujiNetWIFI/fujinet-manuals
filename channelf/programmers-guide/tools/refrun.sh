#!/usr/bin/env bash
# refrun.sh [NAME ...] -- run the Command Reference's examples (tools/refrun.py).
exec python3 "$(dirname "$0")/refrun.py" "$@"
