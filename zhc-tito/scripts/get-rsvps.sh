#!/bin/bash
# tito-get-rsvps.sh - Get RSVPs/registrations for an event

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials
if [ -z "$TITO_API_TOKEN" ]; then
  if [ -f "$SCRIPT_DIR/../../.env/tito.env" ]; then
    source "$SCRIPT_DIR/../../.env/tito.env"
  fi
fi

# Check arguments
if [ $# -lt 2 ]; then
  echo "Usage: $0 <account_slug> <event_slug> [--count|--details]"
  echo ""
  echo "Options:"
  echo "  --count     Show only registration count (default)"
  echo "  --details   Show full registration details"
  exit 1
fi

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
MODE="${3:---count}"

echo "Fetching registrations for $EVENT_SLUG..."

RESPONSE=$(curl -s --request GET \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/registrations" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json")

# Check for errors
if echo "$RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "Error fetching registrations:"
  echo "$RESPONSE" | jq '.errors'
  exit 1
fi

# Output based on mode
if [ "$MODE" = "--count" ]; then
  TOTAL=$(echo "$RESPONSE" | jq -r '.meta.total_count // 0')
  COMPLETE=$(echo "$RESPONSE" | jq -r '[.registrations[] | select(.state == "complete")] | length')
  INCOMPLETE=$(echo "$RESPONSE" | jq -r '[.registrations[] | select(.state == "incomplete")] | length')
  
  echo ""
  echo "RSVP Summary for $EVENT_SLUG:"
  echo "=============================="
  echo "Total registrations: $TOTAL"
  echo "Complete: $COMPLETE"
  echo "Incomplete: $INCOMPLETE"
  
else
  echo ""
  echo "Registrations for $EVENT_SLUG:"
  echo "=============================="
  echo ""
  
  echo "$RESPONSE" | jq -r '.registrations[] | 
    "🎫 \(.name // "N/A")
     Email: \(.email // "N/A")
     State: \(.state)
     Ticket: \(.ticket_name // "N/A")
     Registered: \(.created_at)
     ---"'
fi
