#!/usr/bin/env sh
# Runs `terraform apply` in the current directory with the GitHub provider
# authenticated by the admin-write PAT, passing any arguments through.
# The token comes from a Docker secret mounted at the default /run/secrets/*,
# which Claude Code's own sandbox keeps denied, so this works from the user's own
# terminal only. It is exported in this process alone, never in the calling shell.
set -eu
# Assigned separately from export, so that a missing secret stops the script here.
GITHUB_TOKEN="$(cat /run/secrets/git_auth_token_apply_to_github)"
export GITHUB_TOKEN
exec terraform apply "$@"
