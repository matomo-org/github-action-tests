#!/bin/bash
# Installs packages from the runner image's package lists, and only updates them when that fails.
# apt's own timeouts miss a stalled mirror connection, so every download gets a time limit and 3 attempts.

ubuntu_sources=/etc/apt/sources.list.d/ubuntu.sources
[ -f "$ubuntu_sources" ] || ubuntu_sources=/etc/apt/sources.list

fetch() {
  for attempt in 1 2 3; do
    sudo timeout 120 apt-get -y "$@" && return 0
    echo "::warning::apt-get $1 failed or timed out (attempt $attempt of 3)"
  done
  return 1
}

fetch install --download-only "$@" || {
  # Ubuntu sources only, so a broken third-party repo on the runner image can't fail the update
  fetch update --allow-releaseinfo-change-label -o APT::Update::Error-Mode=any -o Dir::Etc::SourceList="$ubuntu_sources" -o Dir::Etc::SourceParts=- -o APT::Get::List-Cleanup=0 \
    && fetch install --download-only "$@"
} || exit 1
sudo apt-get -y install --no-download "$@"
