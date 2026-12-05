#!/usr/bin/env bats
# Regression test suite for validating Kibana connectivity when using the latest release version.

load "common_setup.bash"

setup_file() {
    export GITHUB_REPO=janopl/ddev-kibana
    export PROJNAME="test-kibana-regression"
    export DDEV_NONINTERACTIVE=true
    export DDEV_NO_INSTRUMENTATION=true

    common_setup_env_basic
    load_bats_libs

    ddev add-on get ddev/ddev-elasticsearch >/dev/null
    ddev add-on get janopl/ddev-kibana >/dev/null
}

setup() {
    load_bats_libs
}

teardown_file() {
    common_teardown_file
}

teardown() {
    if [ -n "${GITHUB_ENV:-}" ]; then
        printf 'TESTDIR=%s\n' "$TESTDIR" >> "$GITHUB_ENV"
    fi
}

# bats test_tags=integration
@test "test_when_release_version_is_latest" {
    set -eu -o pipefail

    ddev start >/dev/null 2>&1

    common_wait_for_kibana

    output=$(ddev exec "curl --fail --silent --show-error --location 'http://kibana:5601/api/status' --header 'Content-Type: application/json' | jq --raw-output '.status.overall.level'")
    assert_output "available"
}
