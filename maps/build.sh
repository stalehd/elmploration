#!/usr/bin/env bash
set -euo pipefail

export ELM_HOME="${PWD}/.elm"

mkdir -p "${ELM_HOME}"
mkdir -p dist
elm make src/Main.elm --output=dist/elm.js
