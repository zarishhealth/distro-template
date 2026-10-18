#!/bin/sh
# Local validation for `distro-template` (GOVERNANCE.md section 6.6).
#
# This repository commits no workflows: every check runs on the machine that made
# the change. Run from anywhere:
#
#   scripts/check.sh                  # every check
#   scripts/check.sh toml schema      # only the named checks
#
# Exit code: 0 every check passed, 1 one or more failed, 2 usage error.
set -eu

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

default_checks="toml schema naming reuse gitleaks"
if [ "$#" -gt 0 ]; then
  checks="$*"
else
  checks="$default_checks"
fi

builder="${BUILDER:-$(cd "$root/.." && pwd)/builder}"

failures=""
skips=""

pass() { echo "==> $1: ok"; }
fail() { echo "==> $1: FAILED" >&2; failures="$failures $1"; }
skip() { echo "==> $1: skipped ($2)"; skips="$skips $1"; }

for check in $checks; do
  case "$check" in
  toml)
    # Every TOML file parses, and a profile's `id` matches its file name.
    if python3 - site.example.toml profiles/*.toml <<'PY'
import sys
import tomllib

status = 0
for path in sys.argv[1:]:
    try:
        with open(path, "rb") as handle:
            data = tomllib.load(handle)
    except Exception as error:  # noqa: BLE001 - report and keep going
        print(f"    invalid TOML: {path}: {error}", file=sys.stderr)
        status = 1
        continue
    print(f"    parsed: {path}")
    if path.startswith("profiles/"):
        expected = path[len("profiles/") : -len(".toml")]
        if data.get("id") != expected:
            print(
                f"    {path}: id is {data.get('id')!r}, expected {expected!r}",
                file=sys.stderr,
            )
            status = 1
raise SystemExit(status)
PY
    then
      pass toml
    else
      fail toml
    fi
    ;;
  schema)
    # `site.example.toml` is the TOML form of `api/json-schema/site-config.schema.json`:
    # snake_case keys here, camelCase keys there.
    schema="$root/../api/json-schema/site-config.schema.json"
    if [ ! -f "$schema" ]; then
      skip schema "the api repository is not beside this one"
    elif ! python3 -c 'import jsonschema' >/dev/null 2>&1; then
      skip schema "the jsonschema module is not installed"
    else
      if python3 - "$schema" <<'PY'
import json
import os
import sys
import tomllib

import jsonschema

with open(sys.argv[1], encoding="utf-8") as handle:
    schema = json.load(handle)
with open("site.example.toml", "rb") as handle:
    raw = tomllib.load(handle)


def camel_case(name: str) -> str:
    head, *rest = name.split("_")
    return head + "".join(word.capitalize() for word in rest)


config = {camel_case(key): value for key, value in raw.items()}

try:
    jsonschema.validate(config, schema)
except jsonschema.ValidationError as error:
    print(f"    site.example.toml: {error.message}", file=sys.stderr)
    raise SystemExit(1) from error

profile = config["profile"]
if not os.path.exists(f"profiles/{profile}.toml"):
    print(
        f"    site.example.toml names a profile that does not exist: {profile!r}",
        file=sys.stderr,
    )
    raise SystemExit(1)
print(f"    site.example.toml valid; profile={profile}")
PY
      then
        pass schema
      else
        fail schema
      fi
    fi
    ;;
  naming)
    lint="$builder/target/debug/zarish-naming-lint"
    if [ ! -x "$lint" ]; then
      skip naming "build it with: cargo build -p zarish-naming-lint (in builder)"
    elif "$lint" check --repo "$root" --name distro-template \
      --config "$builder/policies/naming.toml"; then
      pass naming
    else
      fail naming
    fi
    ;;
  reuse)
    if ! command -v reuse >/dev/null 2>&1; then
      skip reuse "reuse is not installed"
    elif reuse lint; then
      pass reuse
    else
      fail reuse
    fi
    ;;
  gitleaks)
    if ! command -v gitleaks >/dev/null 2>&1; then
      skip gitleaks "gitleaks is not installed"
    elif gitleaks detect --no-git --redact --source .; then
      pass gitleaks
    else
      fail gitleaks
    fi
    ;;
  *)
    echo "unknown check: $check" >&2
    echo "known checks: $default_checks" >&2
    exit 2
    ;;
  esac
done

echo
if [ -n "$skips" ]; then
  echo "skipped:$skips"
fi
if [ -n "$failures" ]; then
  echo "failed:$failures" >&2
  exit 1
fi
echo "all checks passed"
