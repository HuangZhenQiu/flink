#!/usr/bin/env bash
################################################################################
#  Licensed to the Apache Software Foundation (ASF) under one
#  or more contributor license agreements.  See the NOTICE file
#  distributed with this work for additional information
#  regarding copyright ownership.  The ASF licenses this file
#  to you under the Apache License, Version 2.0 (the
#  "License"); you may not use this file except in compliance
#  with the License.  You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS,
#  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  See the License for the specific language governing permissions and
# limitations under the License.
################################################################################

# npm auth, ref doc: https://docs.google.com/document/d/1ymaQLO9UrOcUp3qri_EqXjjrqw01rRY9ChHgRvpyv9U/edit#heading=h.ihqhdqhp2j1y
TOKEN=$(echo -n "ignored:$UNPM_TOKEN" | base64 -w 0)
npm config delete _auth
npm config set _auth $TOKEN

if [ -n "$HADOOP_VERSION" ]; then
  echo  "Found HADDOP_VERSION=$HADOOP_VERSION"
else
  echo "Cannot continue without HADOOP_VERSION, exiting"; exit 1
fi

mvn clean install -DskipTests -Drat.skip=true -e
# Note: the --fail-never below can ignore errors, this is a workaround for flink issue: https://issues.apache.org/jira/browse/FLINK-15832
mvn deploy --fail-never -DskipTests -Drat.skip=true -e -Dhadoop.version=$HADOOP_VERSION -DaltDeploymentRepository=central::default::http://artifactory.uber.internal:4587/artifactory/libs-release-local/
