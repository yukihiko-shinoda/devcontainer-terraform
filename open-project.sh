#!/usr/bin/env bash
# Usage: .devcontainer/open-project.sh <project-name>
# Generates a per-project workspace file from the template and opens VS Code.
# The file goes to the workspace root (the parent of this clone), next to the
# projects, so that this clone stays clean and `git pull` keeps working.
set -euo pipefail

PROJECT="${1:?Usage: $0 <project-name>}"
PROJECT="${PROJECT%/}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="${SCRIPT_DIR}/workspace-template.code-workspace"
WORKSPACE_ROOT="$(dirname "$SCRIPT_DIR")"
OUTPUT="${WORKSPACE_ROOT}/${PROJECT}.code-workspace"

sed "s/__PROJECT__/${PROJECT}/g" "$TEMPLATE" > "$OUTPUT"
code "$OUTPUT"
