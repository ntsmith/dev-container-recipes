#!/bin/bash
# List available PIA VPN servers

echo "Fetching PIA server list..."
echo ""

# Get server list from PIA API (first line only - rest is signature)
SERVER_LIST=$(curl -s "https://serverlist.piaservers.net/vpninfo/servers/v6" | head -1)

if [ -z "$SERVER_LIST" ]; then
    echo "ERROR: Could not fetch server list"
    exit 1
fi

echo "Available PIA VPN regions:"
echo "=========================="
echo ""

# Extract and display regions with WireGuard support
echo "$SERVER_LIST" | jq -r '
.regions[] |
select(.servers.wg != null) |
"\(.id)\t\(.name)"
' | sort -t$'\t' -k2 | awk -F'\t' '{ printf "%-25s %s\n", $1, $2 }'

echo ""
echo "Set VPN_SERVER in your .env file to one of the region IDs above"
echo "Example: VPN_SERVER=us_california"
