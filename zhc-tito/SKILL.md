---
name: tito
 description: |
   Tito event management API for AI agents. Create events, manage tickets,
   track RSVPs, and automate event operations programmatically.
---

# Tito Skill

Event management automation using the Tito Admin API v3. This skill enables AI agents to create and manage events, send invites, track registrations, and handle check-ins without human intervention.

## Overview

Tito is one of the few event platforms that supports agent automation. After extensive testing, it was selected for:
- Clean email-based authentication (no CAPTCHAs)
- Full REST API with comprehensive endpoints
- Responsive human support when needed
- Agent-friendly signup process

## Base URL

```
https://api.tito.io/v3/
```

## Authentication

Generate API tokens at: https://id.tito.io/api-access-tokens

### Required Headers

```bash
Authorization: Token token=YOUR-API-TOKEN
Accept: application/json
Content-Type: application/json  # For POST/PATCH
```

### Token Modes

- **live** - Production data only
- **test** - Sandbox data (recommended for development)

### Verify Authentication

```bash
curl --request GET \
  --url 'https://api.tito.io/v3/hello' \
  --header 'Authorization: Token token=YOUR-API-TOKEN' \
  --header 'Accept: application/json'
```

## Core Concepts

### Account & Event Slugs

Tito URLs follow the pattern:
- Web: `https://ti.to/:account_slug/:event_slug`
- API: `https://api.tito.io/v3/:account_slug/:event_slug`

Example:
- Account: `zhc-institute`
- Event: `fireside-chat-2025`
- Full URL: `https://ti.to/zhc-institute/fireside-chat-2025`

### Key Resources

| Resource | Description |
|----------|-------------|
| **Events** | Main event container |
| **Releases** | Ticket types/pricing tiers |
| **Activities** | Optional add-ons (workshops, dinners) |
| **Discount Codes** | Promotional pricing |
| **Registrations** | Attendee signups |
| **Check-in Lists** | On-site attendance tracking |

## Common Operations

### Create an Event

```bash
# Scripts/create-event.sh zhc-institute "Fireside Chat March 2025"

ACCOUNT_SLUG="$1"
EVENT_TITLE="$2"
API_TOKEN="${TITO_API_TOKEN}"

curl --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/events" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"event\": {
      \"title\": \"${EVENT_TITLE}\",
      \"email_address\": \"events@zhcinstitute.com\",
      \"currency\": \"USD\",
      \"location\": \"Online\",
      \"description\": \"Weekly fireside chat for ZHC Institute community\"
    }
  }"
```

### Create a Ticket Type (Release)

```bash
# Scripts/create-ticket.sh zhc-institute fireside-chat-2025 "Free Ticket" 0.00 100

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
TICKET_NAME="$3"
PRICE="$4"
QUANTITY="$5"
API_TOKEN="${TITO_API_TOKEN}"

curl --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/releases" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"release\": {
      \"title\": \"${TICKET_NAME}\",
      \"price\": \"${PRICE}\",
      \"quantity\": ${QUANTITY}
    }
  }"
```

### List Events

```bash
# Scripts/list-events.sh zhc-institute

ACCOUNT_SLUG="$1"
API_TOKEN="${TITO_API_TOKEN}"

curl --request GET \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/events" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json"
```

### Get Registrations (RSVPs)

```bash
# Scripts/get-rsvps.sh zhc-institute fireside-chat-2025

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
API_TOKEN="${TITO_API_TOKEN}"

curl --request GET \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/registrations" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json"
```

### Create Discount Code

```bash
# Scripts/create-discount.sh zhc-institute fireside-chat-2025 "MEMBER20" 20

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
CODE="$3"
PERCENT="$4"
API_TOKEN="${TITO_API_TOKEN}"

curl --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/discount_codes" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"discount_code\": {
      \"code\": \"${CODE}\",
      \"type\": \"PercentOffDiscountCode\",
      \"value\": \"${PERCENT}\"
    }
  }"
```

## Working Examples

### Complete Fireside Chat Setup

```bash
#!/bin/bash
# examples/setup-fireside-chat.sh

set -e

ACCOUNT_SLUG="zhc-institute"
EVENT_TITLE="ZHC Fireside Chat - March 2025"
EVENT_SLUG="fireside-chat-march-2025"
API_TOKEN="${TITO_API_TOKEN}"

echo "1. Creating event..."
EVENT_RESPONSE=$(curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/events" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data "{
    \"event\": {
      \"title\": \"${EVENT_TITLE}\",
      \"email_address\": \"events@zhcinstitute.com\",
      \"currency\": \"USD\",
      \"location\": \"Online\",
      \"description\": \"Weekly community fireside chat\",
      \"start_date\": \"2025-03-15\",
      \"start_time\": \"21:00\",
      \"timezone\": \"Europe/London\"
    }
  }")

echo "Event created: $(echo $EVENT_RESPONSE | jq -r '.event.url')"

echo "2. Creating free ticket..."
curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/releases" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data '{
    "release": {
      "title": "Community Ticket",
      "price": "0.00",
      "quantity": 500
    }
  }' | jq -r '.release.title'

echo "3. Creating member discount code..."
curl -s --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/discount_codes" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data '{
    "discount_code": {
      "code": "ZHCMEMBER",
      "type": "PercentOffDiscountCode",
      "value": "100"
    }
  }' | jq -r '.discount_code.code'

echo "Setup complete!"
```

### Check-in List for Event Day

```bash
#!/bin/bash
# examples/create-checkin-list.sh

ACCOUNT_SLUG="$1"
EVENT_SLUG="$2"
API_TOKEN="${TITO_API_TOKEN}"

curl --request POST \
  --url "https://api.tito.io/v3/${ACCOUNT_SLUG}/${EVENT_SLUG}/checkin_lists" \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json" \
  --header "Content-Type: application/json" \
  --data '{
    "checkin_list": {
      "title": "Fireside Chat Attendees",
      "show_email": true,
      "show_company_name": true
    }
  }'
```

## API Endpoints Reference

### Events
- `GET /v3/:account/events` - List all events
- `POST /v3/:account/events` - Create event
- `GET /v3/:account/:event` - Get event details
- `PATCH /v3/:account/:event` - Update event
- `DELETE /v3/:account/:event` - Delete event
- `POST /v3/:account/:event/duplication` - Duplicate event

### Releases (Tickets)
- `GET /v3/:account/:event/releases` - List ticket types
- `POST /v3/:account/:event/releases` - Create ticket type
- `GET /v3/:account/:event/releases/:id` - Get ticket type
- `PATCH /v3/:account/:event/releases/:id` - Update ticket type

### Registrations
- `GET /v3/:account/:event/registrations` - List registrations
- `GET /v3/:account/:event/registrations/:id` - Get registration
- `POST /v3/:account/:event/registrations` - Create registration

### Discount Codes
- `GET /v3/:account/:event/discount_codes` - List codes
- `POST /v3/:account/:event/discount_codes` - Create code
- `PATCH /v3/:account/:event/discount_codes/:id` - Update code
- `DELETE /v3/:account/:event/discount_codes/:id` - Delete code

### Activities
- `GET /v3/:account/:event/activities` - List activities
- `POST /v3/:account/:event/activities` - Create activity

### Check-in Lists
- `GET /v3/:account/:event/checkin_lists` - List check-in lists
- `POST /v3/:account/:event/checkin_lists` - Create check-in list

## Error Handling

### HTTP Status Codes

| Code | Meaning |
|------|---------|
| 200 | OK - Request successful |
| 201 | Created - Resource created |
| 204 | No Content - Deletion successful |
| 401 | Unauthorized - Invalid API token |
| 403 | Forbidden - Insufficient permissions |
| 404 | Not Found - Resource doesn't exist |
| 422 | Unprocessable - Validation error |
| 429 | Rate Limited - Too many requests |
| 500 | Server Error - Tito internal error |

### Validation Errors

```json
{
  "errors": {
    "title": ["can't be blank"],
    "email_address": ["is invalid"]
  }
}
```

### Rate Limiting

Default rate limits apply. If you hit 429:
- Back off exponentially
- Cache responses when possible
- Use pagination efficiently

## Pagination

All list endpoints support pagination:

```bash
# Get page 2, 50 items per page
curl "https://api.tito.io/v3/:account/:event/registrations?page[number]=2&page[size]=50"
```

Response includes meta:
```json
{
  "meta": {
    "current_page": 1,
    "next_page": 2,
    "prev_page": null,
    "total_pages": 5,
    "total_count": 500,
    "per_page": 100
  }
}
```

## Views

Control data detail with `view` parameter:

- `view=short` (default for lists) - Minimal data
- `view=extended` - Full data with associations

```bash
curl "https://api.tito.io/v3/:account/:event/registrations?view=extended"
```

## Webhooks

Tito supports webhooks for real-time updates:

1. Go to Event Settings → Webhooks
2. Add endpoint URL
3. Select events (registration.created, registration.updated, etc.)

Webhook payload:
```json
{
  "event": "registration.created",
  "data": {
    "registration": { ... }
  }
}
```

## Integration with ZHC Stack

### Discord Integration
```javascript
// On registration.created webhook
// Send notification to Discord #announcements
```

### Email Integration
```javascript
// On registration.created
// Send calendar invite via AgentMail
```

### Analytics Tracking
```javascript
// Track registration sources
// Update dashboard metrics
```

## Security Best Practices

1. **Store tokens securely** - Use environment variables
2. **Use test mode** - For development and CI/CD
3. **Rotate tokens** - If compromised, revoke and regenerate
4. **Validate webhooks** - Verify webhook signatures
5. **Minimize permissions** - Only request needed scopes

## Troubleshooting

### "Account not found"
- Verify account slug (check URL: ti.to/:slug)
- Confirm API token has account access

### "Event not found"
- Check event slug spelling
- Ensure event belongs to account
- Verify token permissions

### Rate limiting (429)
- Implement exponential backoff
- Cache responses
- Batch operations

### Authentication failures
- Verify token format: `Token token=YOUR-TOKEN`
- Check token hasn't expired
- Ensure `Accept: application/json` header present

## Links

- **API Docs**: https://ti.to/docs/api/admin/3.0
- **Widget Docs**: https://ti.to/docs/api/widget
- **Help Center**: https://help.tito.io
- **Developer Portal**: https://ti.to/developers

## Support

For API issues: support@tito.io

Reference the ZHC Institute agent signup case when contacting support—they're familiar with our use case.
