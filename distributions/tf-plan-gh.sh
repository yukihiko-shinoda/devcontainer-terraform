#!/usr/bin/env sh
# Runs `terraform plan` in the current directory with the GitHub provider
# authenticated by the admin-write PAT, passing any arguments through.
# See tf-apply-gh.sh for how the token is kept from Claude Code and the calling shell.
set -eu
# Assigned separately from export, so that a missing secret stops the script here.
GITHUB_TOKEN="$(cat /run/secrets/git_auth_token_apply_to_github)"
export GITHUB_TOKEN
exec terraform plan "$@"
