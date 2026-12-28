#!/usr/bin/env sh
# Links the shared Claude Code settings of this repository into the workspace
# root (the parent of this clone), because Claude Code looks for them there, not
# in .devcontainer. devcontainer.json runs this on the host as an
# initializeCommand, so it must stay safe to run on every start.
#
# - The link is relative, so that it resolves both on the host and under
#   /workspace in the container.
# - An existing file is never replaced: it belongs to the user.
# - CLAUDE.md is deliberately not linked: it is about maintaining this
#   repository, and Claude Code would load it in every project's session.
set -eu
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
WORKSPACE_ROOT="$(dirname -- "$SCRIPT_DIR")"

# Usage: link <link path relative to the workspace root> <link target>
link() {
  path="$WORKSPACE_ROOT/$1"
  if [ -L "$path" ] && [ "$(readlink "$path")" = "$2" ]; then
    return
  fi
  # -L as well as -e, since -e is false for a broken symlink.
  if [ -e "$path" ] || [ -L "$path" ]; then
    echo "Kept existing $path (not linked to $2)"
    return
  fi
  mkdir -p "$(dirname -- "$path")"
  ln -s "$2" "$path"
  echo "Linked $path -> $2"
}

link .claude/settings.json ../.devcontainer/.claude/settings.json
