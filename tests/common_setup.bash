#!/usr/bin/env bash

load_bats_libs() {
  if command -v brew >/dev/null 2>&1; then
    local BREW_PREFIX
    BREW_PREFIX="$(brew --prefix)"
    load "${BREW_PREFIX}/lib/bats-support/load.bash"
    load "${BREW_PREFIX}/lib/bats-assert/load.bash"
  else
    load "/usr/lib/bats-support/load.bash"
    load "/usr/lib/bats-assert/load.bash"
  fi
}

common_teardown_file() {
  if [ -z "${TESTDIR:-}" ]; then
    return 0
  fi

  if [ -f "${TESTDIR}/.ddev/config.yaml" ]; then
    (
      cd "$TESTDIR" || exit 1
      ddev delete -Oy --clean-containers=false "$PROJNAME"
    ) || return $?
  fi

  if [ -e "$TESTDIR" ]; then
    rm -rf -- "$TESTDIR"
  fi
}

common_prepare_dir() {
  local project_base="${PROJNAME:-testddevkibana}"
  export PROJNAME="${project_base}-${BASHPID}"
  export TESTDIR="${HOME}/tmp/${PROJNAME}"
  export DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" >/dev/null 2>&1 && pwd)/.."
  export DDEV_NON_INTERACTIVE=true

  if [ -e "$TESTDIR" ]; then
    printf 'Test project directory already exists: %s\n' "$TESTDIR" >&2
    return 1
  fi

  mkdir -p "$TESTDIR"
}

common_setup_env_basic() {
  common_prepare_dir || return $?
  cd "$TESTDIR" || return 1
  ddev config --project-name="$PROJNAME" --omit-containers db
}

common_setup_env() {
  common_setup_env_basic || return $?

  ddev add-on get ddev/ddev-elasticsearch >/dev/null
  ddev add-on get "${DIR}" >/dev/null
}

common_setup_env_release() {
  common_setup_env_basic || return $?

  ddev add-on get ddev/ddev-elasticsearch >/dev/null
  ddev add-on get janopl/ddev-kibana >/dev/null
}

common_wait_for_kibana() {
  ddev exec "timeout 60s bash -c 'until curl --fail --silent http://kibana:5601/api/status >/dev/null; do sleep 2; done'"
}

common_kibana_version_and_status() {
  local status_path="$1"

  ddev exec "curl --fail --silent --show-error --location 'http://kibana:5601/api/status' --header 'Content-Type: application/json' | jq --raw-output '[.version.number, ${status_path}] | .[]'"
}
