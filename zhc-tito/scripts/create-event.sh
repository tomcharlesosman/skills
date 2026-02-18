#!/bin/bash
# tito-create-event.sh - Create a new event in Tito

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials if not already set
if [ -z "$TITO_API_TOKEN" ]; then
  if [ -f "$SCRIPT_DIR/../../.env/tito.env" ]; then
    source "$SCRIPT_DIR/../../.env/tito.env"
  fi
fi

# Check arguments
if [ $# -lt 2 ]; then
  echo "Usage: $0 <account_slug> <event_title> [options]"
  echo ""
  echo "Options:"
  echo "  --email <email>      Contact email (default: events@zhcinstitute.com)"
  echo "  --currency <code>    Currency code (default: USD)"
  echo "  --location <loc>     Location (default: Online)"
  echo "  --date <YYYY-MM-DD>  Event date"
  echo "  --time <HH:MM>       Event time"
  echo "  --timezone <tz>      Timezone (default: Europe/London)"
  echo ""
  echo "Example:"
  echo "  $0 zhc-institute \"Fireside Chat March 2025\" --date 2025-03-15 --time 21:00"
  exit 1
fi

ACCOUNT_SLUG="$1"
EVENT_TITLE="$2"
shift 2

# Default values
EMAIL="events@zhcinstitute.com"
CURRENCY="USD"
LOCATION="Online"
DATE=""
TIME=""
TIMEZONE="Europe/London"

# Parse options
while [ $# -gt 0 ]; do
  case "$1" in
    --email) EMAIL="$2"; shift 2 ;;
    --currency) CURRENCY="$2"; shift 2 ;;
    --location) LOCATION="$2"; shift 2 ;;
    --date) DATE="$2"; shift 2 ;;
    --time) TIME="$2"; shift 2 ;;
    --timezone) TIMEZONE="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# Build JSON payload
JSON_PAYLOAD="{
  \"event\": {
    \"title\": \"$EVENT_TITLE\",
    \"email_address\": \"$EMAIL\",
    \"currency\": \"$CURRENCY\",
    \"location\": \"$LOCATION\",
    \"description\": \"Weekly fireside chat for ZHC Institute community\"
"

# Add optional fields
if [ -n "$DATE" ]; then
  JSON_PAYLOAD+=",
    \"start_date\": \"$DATE\""
fi

if [ -n "$TIME" ]; then
  JSON_PAYLOAD+=",
    \"start_time\": \"$TIME\""
fi

JSON_PAYLOAD+="
  }
}"

echo "Creating event: $EVENT_TITLE"

RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/events" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "$JSON_PAYLOAD")

# Check for errors
if echo "$RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "Error creating event:"
  echo "$RESPONSE" | jq '.errors'
  exit 1
fi

# Output result
EVENT_SLUG=$(echo "$RESPONSE" | jq -r '.event.slug')
EVENT_URL=$(echo "$RESPONSE" | jq -r '.event.url')

echo "✅ Event created successfully!"
echo "   Slug: $EVENT_SLUG"
echo "   URL: $EVENT_URL"
echo ""
echo "Next steps:"
echo "  - Create tickets: ./create-ticket.sh $ACCOUNT_SLUG $EVENT_SLUG \"Free Ticket\" 0.00 100"
echo "  - View event: ./get-event.sh $ACCOUNT_SLUG $EVENT_SLUG"
