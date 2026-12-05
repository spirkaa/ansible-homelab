#!/usr/bin/env bash
# Run the rendered watchdog template against faked wg-json / systemd-cat.
# Usage: tests/check_wg/run.sh
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1
PY=.venv/bin/python
[ -x "$PY" ] || PY=python3
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin"
printf '#!/usr/bin/env bash\ncat "$FAKE_WG_JSON"\n'   > "$tmp/bin/wg-json"
printf '#!/usr/bin/env bash\ncat | sed "s/^/LOG /"\n' > "$tmp/bin/systemd-cat"
chmod +x "$tmp/bin/"*
now=$(date +%s)
fail=0

run_case() { # name restart_cmd json
  local name="$1" restart="$2" json="$3" out script
  rm -f "$tmp/restarted"
  printf '%s' "$json" > "$tmp/wg.json"
  script="$tmp/check_wg_$name.sh"
  "$PY" tests/check_wg/render.py wg8 900 "$restart" check_wg_wg8 "$script" || exit 1
  chmod +x "$script"
  out=$(FAKE_WG_JSON="$tmp/wg.json" WG_JSON="$tmp/bin/wg-json" \
        PATH="$tmp/bin:$PATH" bash "$script" 2>&1)
  echo "--- case $name"; echo "$out"
  case "$name" in
    healthy)
      [[ "$out" == *"healthy"* ]] && [ ! -e "$tmp/restarted" ] || { echo "FAIL healthy"; fail=1; } ;;
    stale|never|no-interface|multi-peer-stale)
      [ -e "$tmp/restarted" ] || { echo "FAIL $name: restart not run"; fail=1; } ;;
  esac
}

run_case healthy          "touch $tmp/restarted" \
  "{\"wg8\":{\"peers\":{\"k1\":{\"latestHandshake\":$((now-60))}}}}"
run_case stale            "touch $tmp/restarted" \
  "{\"wg8\":{\"peers\":{\"k1\":{\"latestHandshake\":$((now-1000))}}}}"
run_case never            "touch $tmp/restarted" \
  '{"wg8":{"peers":{"k1":{"latestHandshake":null}}}}'
run_case no-interface     "touch $tmp/restarted" \
  '{}'
run_case multi-peer-stale "touch $tmp/restarted" \
  "{\"wg8\":{\"peers\":{\"k1\":{\"latestHandshake\":$((now-60))},\"k2\":{\"latestHandshake\":$((now-1000))}}}}"

[ "$fail" -eq 0 ] && echo ALL PASS || exit 1
