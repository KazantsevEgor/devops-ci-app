#!/usr/bin/env bash
set -euo pipefail

image=${1:?pass the image name}
port=${2:-5000}
container="devops-ci-smoke-$$"
health=$(mktemp)

cleanup() {
  docker logs "$container" 2>/dev/null || true
  docker rm -f "$container" >/dev/null 2>&1 || true
  rm -f -- "$health"
}
trap cleanup EXIT

docker run -d --name "$container" -p "127.0.0.1:$port:5000" "$image"
for attempt in {1..15}; do
  if curl --fail --silent --show-error --max-time 2 "http://127.0.0.1:$port/health" -o "$health"; then
    python3 -m json.tool "$health"
    python3 - "$health" <<'PY'
import json
from pathlib import Path
import sys
payload = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
assert payload == {"status": "ok"}, f"unexpected /health payload: {payload}"
PY
    docker exec "$container" id
    exit 0
  fi
  sleep 1
done
echo "::error::/health did not respond after 15 attempts" >&2
exit 1
