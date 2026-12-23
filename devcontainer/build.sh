#!/usr/bin/env bash
# Builds the shared `devbase` image. Re-run monthly to update Claude Code, Node
# and system packages, then rebuild your project containers.
set -euo pipefail
cd "$(dirname "$0")"
devcontainer build --workspace-folder base --image-name devbase:latest --no-cache
