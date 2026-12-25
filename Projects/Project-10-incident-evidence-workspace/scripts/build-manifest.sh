#!/usr/bin/env bash
# Usage: build-manifest.sh <bundle_dir>
set -euo pipefail
cd "$1"
find . -type f ! -name MANIFEST.sha256 -printf '%P\0' | sort -z | xargs -0 sha256sum > MANIFEST.sha256
