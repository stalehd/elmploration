#!/usr/bin/env bash
set -euo pipefail

repo_url="${1:-https://github.com/lab5e/osm-sample-tiles.git}"
tmp_dir="$(mktemp -d)"

cleanup() {
  rm -rf "${tmp_dir}"
}

trap cleanup EXIT

git clone --depth 1 "${repo_url}" "${tmp_dir}/osm-sample-tiles"
mkdir -p map
rm -rf map/tiles
cp -R "${tmp_dir}/osm-sample-tiles/map/tiles" map/tiles

echo "Copied sample tiles into map/tiles"
