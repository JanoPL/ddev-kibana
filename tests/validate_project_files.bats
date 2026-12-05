#!/usr/bin/env bats

load "common_setup.bash"

setup() {
    load_bats_libs
}

# bats test_tags=quick
@test "check docker file included in install.yaml" {
   set -eu -o pipefail

   output=$(yq -r '.project_files[2]' < "${BATS_TEST_DIRNAME}/../install.yaml")

   assert_output "./kibana/Dockerfile"
}

# bats test_tags=quick
@test "check healthcheck file included in install.yaml" {
   set -eu -o pipefail

   output=$(yq -r '.project_files[3]' < "${BATS_TEST_DIRNAME}/../install.yaml")

   assert_output "./kibana/healthcheck.sh"
}

# bats test_tags=quick
@test "check config file included in install.yaml" {
    set -eu -o pipefail

    output=$(yq -r '.project_files[1]' < "${BATS_TEST_DIRNAME}/../install.yaml")

    assert_output "./kibana/config.yml"
}
