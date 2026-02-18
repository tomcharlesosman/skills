#!/bin/bash
# tito-config.sh - Configure Tito API credentials

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../../.env/tito.env"

echo "Tito API Configuration"
echo "======================"
echo ""

# Check if config exists
if [ -f "$CONFIG_FILE" ]; then
  echo "Existing config found."
  source "$CONFIG_FILE"
  echo "Current token: ${TITO_API_TOKEN:0:10}..."
  echo ""
  read -p "Update configuration? (y/N): " UPDATE
  if [ "$UPDATE" != "y" ] && [ "$UPDATE" != "Y" ]; then
    echo "Configuration unchanged."
    exit 0
  fi
fi

echo "Get your API token from: https://id.tito.io/api-access-tokens"
echo ""

read -p "Enter your Tito API token: " API_TOKEN
read -p "Default account slug (e.g., zhc-institute): " ACCOUNT_SLUG

# Create .env directory if needed
mkdir -p "$(dirname "$CONFIG_FILE")"

# Write config
cat > "$CONFIG_FILE" << EOF
# Tito API Configuration
# Generated: $(date -u +"%Y-%m-%dT%H:%M:%SZ")

TITO_API_TOKEN="$API_TOKEN"
TITO_ACCOUNT_SLUG="${ACCOUNT_SLUG:-zhc-institute}"
EOF

chmod 600 "$CONFIG_FILE"

echo ""
echo "✅ Configuration saved to: $CONFIG_FILE"
echo ""
echo "Testing connection..."

# Test the token
RESPONSE=$(curl -s --request GET \
  --url 'https://api.tito.io/v3/hello' \
  --header "Authorization: Token token=${API_TOKEN}" \
  --header "Accept: application/json")

if echo "$RESPONSE" | jq -e '.authenticated' > /dev/null 2>&1; then
  echo "✅ Authentication successful!"
  echo "   Accounts: $(echo "$RESPONSE" | jq -r '.accounts | join(", ")')"
else
  echo "❌ Authentication failed. Check your token."
  echo "$RESPONSE" | jq '.errors // .'
  exit 1
fi
