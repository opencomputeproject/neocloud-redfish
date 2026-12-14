#!/usr/bin/env bash
# Run the DMTF Redfish-Interop-Validator for a profile in this repo, against a live BMC or a recorded BMC tree.
#
#   tools/run-validator.sh <profile.json | all> <https://bmc | /path/to/recording>
#
#   all       runs ServiceCore, Platform and Accelerator one after another, each into its own report directory
#             (the per-profile split: service plane / host platform / accelerator).
#   live      TARGET is http(s)://<bmc>. Credentials come from RF_USER and RF_PASSWORD in the environment, for an
#             account with the ReadOnly role. Basic auth, so the run issues GET requests only (no session POST).
#   recording TARGET is a directory in DMTF mockup layout (<dir>/redfish/v1/<path>/index.json, or short form
#             <dir>/<path>/index.json as in the DMTF public mockups), served by the DMTF
#             Redfish-Mockup-Server (set MOCKUP_SERVER to its redfishMockupServer.py). No hardware, no credential.
#
# Environment: LOGDIR (report root, default logs/<LABEL>), LABEL (default: run-<timestamp>; keep hostnames out of it
# if you will share the reports), TIMEOUT (seconds per request, default 30), PORT (mockup server port, default 8443).
#
# Requires: pip install redfish_interop_validator==3.0.5 (3.0.0 crashes on this family's UseCase requirements).
# Recordings also need the DMTF Redfish-Mockup-Server and its dependencies (pip install -r requirements.txt in its clone).
# The validator resolves RequiredProfiles by file name in the profile's own directory, so the family and
# profiles/upstream/ are assembled into a temp dir first: do not point rf_interop_validator at profiles/ directly.
set -euo pipefail
PROFILE_ARG=${1:?usage: run-validator.sh <profile.json|all> <https://bmc|recording-dir>}
TARGET=${2:?usage: run-validator.sh <profile.json|all> <https://bmc|recording-dir>}
HERE=$(cd "$(dirname "$0")/.." && pwd)
LABEL=${LABEL:-run-$(date +%Y%m%d-%H%M%S)}
LOGROOT=${LOGDIR:-$HERE/logs/$LABEL}
TIMEOUT=${TIMEOUT:-30}
PORT=${PORT:-8443}
FAMILY=(OCPNeocloudServiceCore.v0_6_0.json OCPNeocloudPlatform.v0_6_0.json OCPNeocloudAccelerator.v0_6_0.json)

command -v rf_interop_validator >/dev/null || { echo "rf_interop_validator not found: pip install redfish_interop_validator==3.0.5" >&2; exit 2; }
VERSION=$(python3 -c "import importlib.metadata as m; print(m.version('redfish_interop_validator'))" 2>/dev/null || echo unknown)
if [ "$VERSION" != unknown ] && [ "$(printf '%s\n3.0.5\n' "$VERSION" | sort -V | head -1)" != 3.0.5 ]; then
  echo "warning: redfish_interop_validator $VERSION is older than 3.0.5; 3.0.0 aborts on UseCase requirements" >&2
fi

if [ "$PROFILE_ARG" = all ]; then PROFILES=("${FAMILY[@]}"); else PROFILES=("$(basename "$PROFILE_ARG")"); fi

WORK=$(mktemp -d)
BMC=
trap 'if [ -n "$BMC" ]; then kill "$BMC" 2>/dev/null || true; fi; rm -rf "$WORK"' EXIT
cp "$HERE"/profiles/*.json "$HERE"/profiles/upstream/*.json "$WORK"/
for p in "${PROFILES[@]}"; do [ -f "$WORK/$p" ] || { echo "no such profile in profiles/: $p" >&2; exit 2; }; done

case "$TARGET" in
  http://*|https://*)
    : "${RF_USER:?set RF_USER to a BMC account with the ReadOnly role}"
    : "${RF_PASSWORD:?set RF_PASSWORD}"
    RHOST=${TARGET%/}; USER_=$RF_USER; PASS_=$RF_PASSWORD; MODE=live ;;
  *)
    if [ -d "$TARGET/redfish/v1" ]; then SHORT=
    elif [ -f "$TARGET/index.json" ]; then SHORT=-S   # short form: the directory is /redfish/v1 itself (DMTF public mockups)
    else echo "$TARGET is not a recording in mockup layout (no redfish/v1/ and no index.json)" >&2; exit 2; fi
    MOCKUP_SERVER=${MOCKUP_SERVER:-redfishMockupServer.py}
    python3 "$MOCKUP_SERVER" -D "$TARGET" -H 127.0.0.1 -p "$PORT" $SHORT &
    BMC=$!
    UP=
    for _ in $(seq 1 20); do curl -fs "http://127.0.0.1:${PORT}/redfish/v1/" >/dev/null && { UP=1; break; }; sleep 0.5; done
    [ -n "$UP" ] || { echo "mockup server did not start on port $PORT (pip install -r requirements.txt in the Redfish-Mockup-Server clone)" >&2; exit 2; }
    RHOST="http://127.0.0.1:${PORT}"; USER_=x; PASS_=x; MODE=recording ;;
esac

mkdir -p "$LOGROOT"
{
  echo "date_utc: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "mode: $MODE"
  echo "validator: redfish_interop_validator $VERSION"
  echo "profiles_commit: $(git -C "$HERE" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  echo "profiles: ${PROFILES[*]}"
  echo "options: --authtype Basic --nooemcheck --timeout $TIMEOUT"
} > "$LOGROOT/run-info.txt"

for p in "${PROFILES[@]}"; do
  echo "=== ${p%.json} ==="
  rf_interop_validator -u "$USER_" -p "$PASS_" --authtype Basic -r "$RHOST" \
    --logdir "$LOGROOT/${p%.json}" --timeout "$TIMEOUT" --nooemcheck "$WORK/$p" || true
done
echo "reports: $LOGROOT"
