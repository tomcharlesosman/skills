#!/bin/bash
# tito-update-event.sh - Update event details

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials
if [ -z "$TITO_API_TOKEN" ]; then
  if [ -f "$SCRIPT_DIR/../../.env/tito.env" ]; then
    source "$SCRIPT_DIR/../../.env/tito.env"
  fi
fi

# Check arguments
if [ $# -lt 3 ]; then
  echo "Usage: $0 <account_slug> <event_slug> <field=value> [field=value ...]"
  echo ""
  echo "Updatable fields:"
  echo "  title, description, location, email_address"
  echo "  start_date, start_time, end_date, end_time"
  echo "  timezone, currency, live (true/false)"
  echo ""
  echo "Example:"
  echo "  $0 zhc-institute fireside-chat-2025 \"title=Fireside Chat - April 2025\" \"location=Discord\""
  exit 1
fi

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
shift 2

# Build update JSON
UPDATE_FIELDS=""
for pair in "$@"; do
  key="${pair%%=*}"
  value="${pair#*=}"
  
  if [ -n "$UPDATE_FIELDS" ]; then
    UPDATE_FIELDS+=","
  fi
  
  # Handle booleans vs strings
  if [ "$value" = "true" ] || [ "$value" = "false" ]; then
    UPDATE_FIELDS+="\"$key\": $value"
  else
    UPDATE_FIELDS+="\"$key\": \"$value\""
  fi
done

JSON_PAYLOAD="{\"event\": {$UPDATE_FIELDS}}"

echo "Updating event: $EVENT_SLUG"

RESPONSE=$(curl -s --request PATCH \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "$JSON_PAYLOAD")

# Check for errors
if echo "$RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "Error updating event:"
  echo "$RESPONSE" | jq '.errors'
  exit 1
fi

echo "✅ Event updated successfully!"
echo "   Title: $(echo "$RESPONSE" | jq -r '.event.title')"
echo "   URL: $(echo "$RESPONSE" | jq -r '.event.url')"
