###############################################################################
#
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
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.
#
###############################################################################
FROM python:3.12-slim AS build

RUN apt-get update -y && \
    apt-get install -y --no-install-recommends binutils && \
    rm -rf /var/lib/apt/lists/*

# install bufr2geojson, without pip in the virtual environment, strip debug
# symbols from the bundled libraries and put the ecCodes tools on the path
COPY . /tmp/bufr2geojson
RUN python3 -m venv --without-pip /venv && \
    pip3 --python /venv/bin/python install --no-cache-dir /tmp/bufr2geojson && \
    find /venv/lib -name "*.so*" -type f -exec strip --strip-unneeded {} + && \
    ln -s /venv/lib/python3*/site-packages/eccodeslib/bin/* /venv/bin/

# final image
FROM python:3.12-slim

# libeccodes-data provides the BUFR code / flag tables (not included in the
# ecCodes pip wheels), udunits is required by cfunits
RUN apt-get update -y && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends libudunits2-0 libeccodes-data && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /venv /venv
ENV PATH=/venv/bin:$PATH

WORKDIR /local
