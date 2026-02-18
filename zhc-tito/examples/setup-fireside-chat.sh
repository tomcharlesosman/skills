#!/bin/bash
# examples/setup-fireside-chat.sh - Complete fireside chat event setup
# This is a working example of creating an event with tickets and discount codes

set -e

# Configuration
ACCOUNT_SLUG="${TITO_ACCOUNT_SLUG:-zhc-institute}"
EVENT_TITLE="ZHC Fireside Chat - $(date +"%B %Y")"
EVENT_SLUG="fireside-chat-$(date +"%b-%Y" | tr '[:upper:]' '[:lower:]')"

# Check for API token
if [ -z "$TITO_API_TOKEN" ]; then
  echo "❌ TITO_API_TOKEN not set"
  echo "Run: ./scripts/config.sh to configure"
  exit 1
fi

echo "========================================"
echo "Setting up Fireside Chat Event"
echo "========================================"
echo ""
echo "Account: $ACCOUNT_SLUG"
echo "Event: $EVENT_TITLE"
echo "Slug: $EVENT_SLUG"
echo ""

# Step 1: Create Event
echo "1️⃣  Creating event..."

# Calculate next Wednesday at 9pm CET
NEXT_WED=$(date -d "next Wednesday" +"%Y-%m-%d" 2>/dev/null || date -v+wed +"%Y-%m-%d")

EVENT_RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/events" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"event\": {
      \"title\": \"${EVENT_TITLE}\",
      \"email_address\": \"events@zhcinstitute.com\",
      \"currency\": \"USD\",
      \"location\": \"Online (Discord)\",
      \"description\": \"Weekly fireside chat for the ZHC Institute community. Join us for insights on building zero-human companies.\",
      \"start_date\": \"${NEXT_WED}\",
      \"start_time\": \"21:00\",
      \"timezone\": \"Europe/London\",
      \"private\": false
    }
  }")

if echo "$EVENT_RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "❌ Error creating event:"
  echo "$EVENT_RESPONSE" | jq '.errors'
  exit 1
fi

ACTUAL_SLUG=$(echo "$EVENT_RESPONSE" | jq -r '.event.slug')
EVENT_URL=$(echo "$EVENT_RESPONSE" | jq -r '.event.url')

echo "   ✅ Event created: $EVENT_URL"

# Step 2: Create Free Ticket
echo ""
echo "2️⃣  Creating free community ticket..."

TICKET_RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${ACTUAL_SLUG}/releases" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data '{
    "release": {
      "title": "Community Ticket",
      "price": "0.00",
      "quantity": 500,
      "description": "Free ticket for ZHC community members"
    }
  }')

if echo "$TICKET_RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "   ❌ Error creating ticket:"
  echo "$TICKET_RESPONSE" | jq '.errors'
else
  echo "   ✅ Ticket created: $(echo "$TICKET_RESPONSE" | jq -r '.release.title')"
fi

# Step 3: Create Member Discount Code
echo ""
echo "3️⃣  Creating member discount code..."

DISCOUNT_RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${ACTUAL_SLUG}/discount_codes" \
  --header "Authorization: Token token=${TITO_API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data '{
    "discount_code": {
      "code": "ZHCMEMBER",
      "type": "PercentOffDiscountCode",
      "value": "100",
      "quantity": 100
    }
  }')

if echo "$DISCOUNT_RESPONSE" | jq -e '.errors' > /dev/null 2>&1; then
  echo "   ❌ Error creating discount:"
  echo "$DISCOUNT_RESPONSE" | jq '.errors'
else
  echo "   ✅ Discount code created: $(echo "$DISCOUNT_RESPONSE" | jq -r '.discount_code.code')"
fi

# Summary
echo ""
echo "========================================"
echo "Setup Complete! 🎉"
echo "========================================"
echo ""
echo "Event: $EVENT_TITLE"
echo "URL: $EVENT_URL"
echo "Date: $NEXT_WED at 21:00 CET"
echo ""
echo "Next steps:"
echo "  - Review and publish event: https://id.tito.io/$ACCOUNT_SLUG/$ACTUAL_SLUG"
echo "  - Test registration flow"
echo "  - Share event link with community"
echo "  - Set up Discord event"
echo ""
echo "Check RSVPs: ./scripts/get-rsvps.sh $ACCOUNT_SLUG $ACTUAL_SLUG"
