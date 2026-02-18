#!/bin/bash
# tito-create-ticket.sh - Create a ticket type (release) for an event

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load credentials
if [ -z "$TITO_API_TOKEN" ]; then
  if [ -f "$SCRIPT_DIR/../../.env/tito.env" ]; then
    source "$SCRIPT_DIR/../../.env/tito.env"
  fi
fi

# Check arguments
if [ $# -lt 4 ]; then
  echo "Usage: $0 <account_slug> <event_slug> <ticket_name> <price> [quantity]"
  echo ""
  echo "Arguments:"
  echo "  account_slug    Your Tito account slug (e.g., zhc-institute)"
  echo "  event_slug      The event slug (e.g., fireside-chat-march-2025)"
  echo "  ticket_name     Name of the ticket type (e.g., 'Free Ticket')"
  echo "  price           Price as decimal (e.g., 0.00 for free)"
  echo "  quantity        Max tickets available (default: 100)"
  echo ""
  echo "Examples:"
  echo "  $0 zhc-institute fireside-chat-2025 'Free Ticket' 0.00 500"
  echo "  $0 zhc-institute conference-2025 'VIP Pass' 299.00 50"
  exit 1
fi

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
TICKET_NAME="$3"
PRICE="$4"
QUANTITY="${5:-100}"

echo "Creating ticket: $TICKET_NAME ($PRICE, qty: $QUANTITY)"

RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/releases" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"release\": {
      \"title\": \"$TICKET_NAME\",
      \"price\": \"$PRICE\",
      \"quantity\": $QUANTITY
    }
  }")

# Check for errors
if echo "$RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "Error creating ticket:"
  echo "$RESPONSE" | jq '.errors'
  exit 1
fi

# Output result
TICKET_ID=$(echo "$RESPONSE" | jq -r '.release.id')

echo "✅ Ticket created successfully!"
echo "   ID: $TICKET_ID"
echo "   Name: $(echo "$RESPONSE" | jq -r '.release.title')"
echo "   Price: $(echo "$RESPONSE" | jq -r '.release.price')"
echo "   Quantity: $(echo "$RESPONSE" | jq -r '.release.quantity')"
