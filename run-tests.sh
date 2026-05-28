#!/usr/bin/env bash
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -euo pipefail

# Run unit tests for Uber's Flink fork.
# Skips Rat license checks and integration tests to keep CI fast.
# Set FLINK_TEST_MODULES to a comma-separated list of module paths to restrict scope.

echo "=== Flink CI Test Run ==="
echo "Java version: $(java -version 2>&1 | head -1)"
echo "Maven version: $(mvn --version | head -1)"
echo "Branch: ${BUILDKITE_BRANCH:-local}"
echo "Commit: ${BUILDKITE_COMMIT:-$(git rev-parse HEAD)}"

MVN_OPTS=(
  -Drat.skip=true
  -Dmaven.javadoc.skip=true
  -Dsurefire.failIfNoSpecifiedTests=false
  -Dflink.markBundledAsOptional=false
  -Denforcer.skip=true
  --no-transfer-progress
)

# Modules containing Uber-specific changes. Override via FLINK_TEST_MODULES env var.
DEFAULT_TEST_MODULES="flink-runtime,flink-streaming-java,flink-state-backends/flink-statebackend-rocksdb,flink-core,flink-table"
TEST_MODULES="${FLINK_TEST_MODULES:-$DEFAULT_TEST_MODULES}"

# Package only the test modules and their transitive dependencies (-am = also-make).
# This avoids building flink-dist, flink-python, flink-runtime-web which are
# not needed for testing and cause failures due to missing npm/python tooling.
echo "--- Packaging test modules and dependencies (no tests)"
mvn package -DskipTests -am \
  --projects "$TEST_MODULES" \
  "${MVN_OPTS[@]}"

echo "--- Running tests for modules: $TEST_MODULES"
mvn test -pl "$TEST_MODULES" "${MVN_OPTS[@]}"
