#!/usr/bin/env bash
#------------------------------------------------------------------------------
# Builds the Hugo site on Vercel.
# Pins Hugo to the same version used locally and initializes the theme submodule.
#------------------------------------------------------------------------------

set -euo pipefail

# Tool versions / settings
HUGO_VERSION=0.163.3
TZ=Asia/Singapore
export TZ

# Cache directory persisted across Vercel builds
HUGO_CACHEDIR="${PWD}/.vercel/cache/hugo"
export HUGO_CACHEDIR

# Temp dir for downloads, cleaned up on exit
build_temp_dir=$(mktemp -d)
cleanup() {
  if [[ -n "${build_temp_dir:-}" && -d "${build_temp_dir}" ]]; then
    rm -rf "${build_temp_dir}"
  fi
}
trap cleanup EXIT SIGINT SIGTERM

# Install Hugo (extended, to match local)
echo "Installing Hugo ${HUGO_VERSION}..."
curl -sfL --output-dir "${build_temp_dir}" -O \
  "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"
mkdir -p "${HOME}/.local/hugo"
tar -C "${HOME}/.local/hugo" -xf "${build_temp_dir}/hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"
export PATH="${HOME}/.local/hugo:${PATH}"
hugo version

# Initialize the theme (Git submodule)
if [[ -f .gitmodules ]]; then
  echo "Initializing Git submodules..."
  git submodule update --init --recursive
fi

# Build
echo "Building the site..."
hugo build --gc --minify
