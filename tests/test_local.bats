#!/usr/bin/env bats

load "common_setup.bash"

setup_file() {
    export PROJNAME="test-kibana-local-dir"
    common_setup_env
}

setup() {
    load_bats_libs
}

teardown_file() {
    common_teardown_file
}

# bats test_tags=integration
@test "test_local_when_version_is_latest" {
    set -eu -o pipefail

    ddev start >/dev/null 2>&1
    common_wait_for_kibana

    output=$(ddev exec "curl --fail --silent --show-error --location 'http://kibana:5601/api/status' --header 'Content-Type: application/json' | jq --raw-output '.status.overall.level'")
    assert_output "available"
}
