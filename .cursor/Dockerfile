# Swift toolchain on Ubuntu 24.04 (noble), matching the toolchain this repo's
# code targets. The official image provides swift, swiftc, and Swift Package
# Manager out of the box. git and curl are added for source checkout and tooling.
FROM swift:6.3.3-noble

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
    && rm -rf /var/lib/apt/lists/*
