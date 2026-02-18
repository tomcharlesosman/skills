#!/bin/bash
# tito-list-events.sh - List all events for an account

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials
if [ -z "$TITO_API_TOKEN" ]; then
  if [ -f "$SCRIPT_DIR/../../.env/tito.env" ]; then
    source "$SCRIPT_DIR/../../.env/tito.env"
  fi
fi

# Check arguments
if [ $# -lt 1 ]; then
  echo "Usage: $0 <account_slug> [--past|--upcoming|--all]"
  echo ""
  echo "Options:"
  echo "  --past      Show past events"
  echo "  --upcoming  Show upcoming events (default)"
  echo "  --all       Show all events"
  exit 1
fi

ACCOUNT_SLUG="$1"
FILTER="${2:---upcoming}"

# Determine endpoint
ENDPOINT="https://api.tito.io/v3/${ACCOUNT_SLUG}/events"
case "$FILTER" in
  --past) ENDPOINT="${ENDPOINT}/past" ;;
  --all) ;; # Default endpoint lists all
  --upcoming) ;; # Default behavior
esac

echo "Fetching events..."

RESPONSE=$(curl -s --request GET \
  --url "$ENDPOINT" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json")

# Check for errors
if echo "$RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "Error fetching events:"
  echo "$RESPONSE" | jq '.errors'
  exit 1
fi

# Output formatted list
echo ""
echo "Events for $ACCOUNT_SLUG:"
echo "========================"
echo ""

echo "$RESPONSE" | jq -r '.events[] | 
  "📅 \(.title)
   Slug: \(.slug)
   Date: \(.start_date // "TBD")
   URL: \(.url)
   Status: \(if .live then "Live" else "Draft" end)
   ---"'

# Show pagination info
TOTAL=$(echo "$RESPONSE" | jq -r '.meta.total_count // 0')
echo ""
echo "Total events: $TOTAL"
