#!/usr/bin/env bash
# Exits 0 if the token stored in .env can get an OAuth access token from its catalog.
# Usage: scripts/check_token.sh horizon | open_sharing
set -uo pipefail
cd "$(dirname "$0")/.."
[[ -f .env ]] || exit 1
set -a; source .env; set +a

case "${1:-}" in
  horizon)
    [[ -n "${HORIZON_PAT:-}" && -n "${SNOWFLAKE_ACCOUNT_HOST:-}" ]] || exit 1
    URL="https://${SNOWFLAKE_ACCOUNT_HOST}/polaris/api/catalog/v1/oauth/tokens"
    SECRET=$HORIZON_PAT; SCOPE="session:role:IRC_DEMO_CONSUMER" ;;
  open_sharing)
    [[ -n "${ODS_PAT:-}" && -n "${ODS_OAUTH_TOKEN_URI:-}" ]] || exit 1
    URL=$ODS_OAUTH_TOKEN_URI; SECRET=$ODS_PAT; SCOPE=$ODS_SCOPE ;;
  *) echo "usage: $0 horizon|open_sharing" >&2; exit 2 ;;
esac

CODE=$(curl -s -o /dev/null -w '%{http_code}' -X POST "$URL" \
  --data-urlencode grant_type=client_credentials \
  --data-urlencode "scope=$SCOPE" \
  --data-urlencode "client_secret=$SECRET")
[[ "$CODE" == 200 ]]
