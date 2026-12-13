#!/usr/bin/env bash
# Prints sub, aud, ref and environment from the OIDC token. Never prints the token itself.
set -euo pipefail
TOKEN=$(curl -sH "Authorization: bearer $ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
  "$ACTIONS_ID_TOKEN_REQUEST_URL&audience=sts.amazonaws.com" | jq -r .value)
echo "::add-mask::$TOKEN"
echo "$TOKEN" | cut -d. -f2 | tr '_-' '/+' \
  | awk '{ while (length($0)%4) $0=$0"="; print }' | base64 -d \
  | jq -r '"sub=" + .sub, "aud=" + .aud, "ref=" + .ref, "environment=" + (.environment // "none")'
