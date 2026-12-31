#!/usr/bin/env bats

load "common_setup.bash"

setup_file() {
    export PROJNAME="test-kibana-local-dir-8"
    common_setup_env
}

setup() {
    load_bats_libs
}

teardown_file() {
    common_teardown_file
}


# bats test_tags=integration
@test "test_local_when_version_is_8_19_26" {
    set -euo pipefail

    cp .ddev/elasticsearch/docker-compose.elasticsearch8.yaml .ddev/
    
    yq --version >&3
    yq -e -i '.services.kibana.build.args[0] = "KIBANA_VERSION=8.19.26"' ./.ddev/docker-compose.kibana.yaml
    yq -e -i '.services.kibana.environment.KIBANA_VERSION = "8.19.26"' ./.ddev/docker-compose.kibana.yaml

    ddev start >/dev/null 2>&1
    
    common_wait_for_kibana

    output=$(common_kibana_version_and_status '.status.overall.level')
    assert_output $'8.19.26\navailable'
}
