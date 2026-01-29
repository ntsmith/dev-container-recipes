#!/bin/bash
set -e

# PIA VPN WireGuard Connection Script
# Uses PIA's official WireGuard API with proper certificate verification
# Reference: https://github.com/pia-foss/manual-connections

PIA_DIR="/opt/piavpn"
WG_INTERFACE="pia"
WG_CONF="/etc/wireguard/${WG_INTERFACE}.conf"

# Check for credentials
if [ -z "$PIA_USER" ] || [ -z "$PIA_PASS" ]; then
    echo "ERROR: PIA_USER and PIA_PASS environment variables must be set"
    echo "Create a .env file with your PIA credentials (see .env.example)"
    exit 1
fi

# Determine region
REGION="${VPN_SERVER:-us_california}"
echo "Connecting to PIA VPN in region: $REGION"

# --- Step 1: Get authentication token from PIA API ---
echo "Authenticating with PIA (HTTPS with certificate verification)..."

# Wait for network to be ready
sleep 2

# Authenticate with PIA's API using HTTPS (curl verifies certificates by default)
TOKEN_RESPONSE=$(curl -s --max-time 15 \
    --fail \
    --request POST \
    --form "username=$PIA_USER" \
    --form "password=$PIA_PASS" \
    "https://www.privateinternetaccess.com/api/client/v2/token" 2>&1)
CURL_EXIT=$?

if [ $CURL_EXIT -ne 0 ]; then
    echo "ERROR: Authentication failed (curl exit code: $CURL_EXIT)"
    echo "Response: $TOKEN_RESPONSE"
    exit 1
fi

PIA_TOKEN=$(echo "$TOKEN_RESPONSE" | jq -r '.token // empty' 2>/dev/null)

if [ -z "$PIA_TOKEN" ]; then
    echo "ERROR: Failed to get PIA token"
    echo "Response: $TOKEN_RESPONSE"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Verify PIA_USER and PIA_PASS in .env are correct"
    echo "  2. Check your PIA subscription is active"
    echo "  3. Ensure PIA_USER is your username (p-number format), not email"
    exit 1
fi
echo "Authentication successful (token obtained via verified HTTPS)"

# --- Step 2: Get server list and find server for region ---
echo "Fetching server list (HTTPS with certificate verification)..."

# Get server list - first line is JSON, rest is signature
SERVER_LIST=$(curl -s --fail "https://serverlist.piaservers.net/vpninfo/servers/v6" | head -1)

if [ $? -ne 0 ] || ! echo "$SERVER_LIST" | jq empty 2>/dev/null; then
    echo "ERROR: Failed to fetch server list"
    exit 1
fi

# Extract region data
REGION_DATA=$(echo "$SERVER_LIST" | jq --arg region "$REGION" -r '.regions[] | select(.id==$region)')

if [ -z "$REGION_DATA" ] || [ "$REGION_DATA" = "null" ]; then
    echo "ERROR: Could not find region: $REGION"
    echo ""
    echo "Available regions:"
    echo "$SERVER_LIST" | jq -r '.regions[] | .id' | head -20
    exit 1
fi

# Get WireGuard server
WG_SERVER_IP=$(echo "$REGION_DATA" | jq -r '.servers.wg[0].ip')
WG_HOSTNAME=$(echo "$REGION_DATA" | jq -r '.servers.wg[0].cn')

if [ -z "$WG_SERVER_IP" ] || [ "$WG_SERVER_IP" = "null" ]; then
    echo "ERROR: No WireGuard server found for region: $REGION"
    exit 1
fi

echo "Server IP: $WG_SERVER_IP"
echo "Server hostname: $WG_HOSTNAME"

# --- Step 3: Generate WireGuard keys ---
echo "Generating WireGuard key pair..."

PRIVATE_KEY=$(wg genkey)
PUBLIC_KEY=$(echo "$PRIVATE_KEY" | wg pubkey)

echo "Public key generated: ${PUBLIC_KEY:0:20}..."

# --- Step 4: Add key to PIA account and get server configuration ---
echo "Registering WireGuard key with PIA (HTTPS with certificate verification)..."

# Add key to PIA account using PIA's CA certificate for verification
# Use --connect-to to route hostname to IP while preserving certificate verification
WG_RESPONSE=$(curl -s --fail --max-time 10 \
    --connect-to "${WG_HOSTNAME}::${WG_SERVER_IP}:" \
    --cacert "${PIA_DIR}/ca.rsa.4096.crt" \
    -G --data-urlencode "pt=$PIA_TOKEN" \
    --data-urlencode "pubkey=$PUBLIC_KEY" \
    "https://${WG_HOSTNAME}:1337/addKey" 2>&1)
CURL_EXIT=$?

if [ $CURL_EXIT -ne 0 ]; then
    echo "ERROR: Failed to add WireGuard key (curl exit code: $CURL_EXIT)"
    echo "Response: $WG_RESPONSE"
    exit 1
fi

# Extract server configuration
SERVER_KEY=$(echo "$WG_RESPONSE" | jq -r '.server_key // empty')
SERVER_PORT=$(echo "$WG_RESPONSE" | jq -r '.server_port // empty')
SERVER_IP=$(echo "$WG_RESPONSE" | jq -r '.server_ip // empty')
SERVER_VIP=$(echo "$WG_RESPONSE" | jq -r '.server_vip // empty')
PEER_IP=$(echo "$WG_RESPONSE" | jq -r '.peer_ip // empty')
DNS_SERVERS=$(echo "$WG_RESPONSE" | jq -r '.dns_servers[0] // "10.0.0.242"')

if [ -z "$SERVER_KEY" ] || [ "$SERVER_KEY" = "null" ]; then
    echo "ERROR: Failed to get server configuration"
    echo "Response: $WG_RESPONSE"
    exit 1
fi

echo "WireGuard key registered successfully"
echo "Server port: $SERVER_PORT"
echo "Peer IP: $PEER_IP"
echo "DNS servers: $DNS_SERVERS"

# --- Step 5: Create WireGuard configuration ---
echo "Creating WireGuard configuration..."

mkdir -p /etc/wireguard

cat > "$WG_CONF" << EOF
[Interface]
PrivateKey = $PRIVATE_KEY
Address = $PEER_IP
# DNS configuration skipped - managed by Docker in container environment
# DNS = $DNS_SERVERS

[Peer]
PublicKey = $SERVER_KEY
Endpoint = ${SERVER_IP}:${SERVER_PORT}
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
EOF

chmod 600 "$WG_CONF"

echo "WireGuard configuration created at: $WG_CONF"

# --- Step 6: Start WireGuard ---
echo "Starting WireGuard interface..."

# Bring up WireGuard interface
wg-quick up "$WG_INTERFACE"

# Wait a moment for the interface to be fully up
sleep 2

# Verify interface is up
if ! wg show "$WG_INTERFACE" &>/dev/null; then
    echo "ERROR: WireGuard interface failed to start"
    exit 1
fi

echo "WireGuard interface is up"

# --- Step 7: Enable kill switch ---
echo "Enabling kill switch..."
/usr/local/bin/kill-switch.sh enable

# --- Step 8: Verify connection ---
echo ""
echo "VPN connected successfully!"
echo ""
echo "Connection details:"
wg show "$WG_INTERFACE"
echo ""

# Get public IP to verify we're connected through VPN
PUBLIC_IP=$(curl -s --max-time 5 https://ipinfo.io/ip 2>/dev/null || echo "Unable to determine")
echo "Your public IP: $PUBLIC_IP"
echo ""
echo "All network traffic is now routed through PIA's WireGuard VPN"
echo "Certificate verification: ENABLED (verified via HTTPS during authentication)"
