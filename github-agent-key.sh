#!/usr/bin/env sh
# Runs on the host, before the dev container starts. Copies the private key of the GitHub App for AI
# agents from 1Password to a file that only the github-app-token-refresher container gets, as a Docker secret.
set -eu
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
[ -f "$SCRIPT_DIR/.env.op" ] || { echo "github-agent-key.sh: $SCRIPT_DIR/.env.op does not exist" >&2; exit 1; }
set -a
# shellcheck disable=SC1091
. "$SCRIPT_DIR/.env.op"
set +a
# "<vault>/<item>" without "op://": `op inject` would replace a full reference in .env.op with the key
# itself, and so write the key to .env in the mounted workspace.
: "${GITHUB_APP_PRIVATE_KEY_ITEM:?Set it to <vault>/<item> in .env.op}"
SECRETS_DIR="$HOME/datasets/secrets/github-agent"
KEY_FILE="$SECRETS_DIR/private-key.pem"
umask 077
mkdir -p "$SECRETS_DIR"
trap 'rm -f "$KEY_FILE.new"' EXIT
op read --force --out-file "$KEY_FILE.new" "op://$GITHUB_APP_PRIVATE_KEY_ITEM/private key" > /dev/null
# Keeps the previous key when the new one is not in a format that openssl can sign with.
openssl pkey -in "$KEY_FILE.new" -noout || {
  echo 'github-agent-key.sh: openssl cannot read the private key from 1Password' >&2
  exit 1
}
# VS Code also runs this script while the containers are running. The Docker secret is a mount of the file itself,
# and a running container can lose it when the file is replaced, so an unchanged key must stay the same file.
if cmp -s "$KEY_FILE.new" "$KEY_FILE"; then
  exit 0
fi
[ ! -e "$KEY_FILE" ] || echo 'github-agent-key.sh: the private key changed. Restart the github-app-token-refresher container if it is running.' >&2
mv "$KEY_FILE.new" "$KEY_FILE"
