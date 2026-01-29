#!/bin/bash
# Kill switch - blocks all traffic except through VPN tunnel

ACTION="${1:-enable}"
VPN_SERVER_IPS="${2:-}"  # Space-separated list of VPN server IPs

# Get the default gateway/interface for initial VPN connection
get_default_interface() {
    ip route | grep default | awk '{print $5}' | head -1
}

get_default_gateway() {
    ip route | grep default | awk '{print $3}' | head -1
}

enable_kill_switch() {
    echo "Enabling VPN kill switch..."

    DEFAULT_IF=$(get_default_interface)
    DEFAULT_GW=$(get_default_gateway)

    # Flush existing rules
    iptables -F
    iptables -X

    # Default policies - drop everything
    iptables -P INPUT DROP
    iptables -P FORWARD DROP
    iptables -P OUTPUT DROP

    # Allow loopback
    iptables -A INPUT -i lo -j ACCEPT
    iptables -A OUTPUT -o lo -j ACCEPT

    # Allow established connections
    iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    iptables -A OUTPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

    # Allow connection to PIA WireGuard servers
    # WireGuard uses UDP on port 1337 and various other ports returned by API
    echo "Allowing WireGuard VPN connections on PIA ports..."
    iptables -A OUTPUT -o "$DEFAULT_IF" -p udp --dport 1337 -j ACCEPT
    iptables -A OUTPUT -o "$DEFAULT_IF" -p udp --dport 1280:1390 -j ACCEPT

    # Allow all traffic through the WireGuard VPN tunnel (interface: pia)
    iptables -A INPUT -i pia -j ACCEPT
    iptables -A OUTPUT -o pia -j ACCEPT

    # Allow DHCP (needed for some container networks)
    iptables -A OUTPUT -p udp --dport 67:68 -j ACCEPT
    iptables -A INPUT -p udp --sport 67:68 -j ACCEPT

    echo "Kill switch enabled - only VPN traffic allowed"
}

disable_kill_switch() {
    echo "Disabling VPN kill switch..."

    iptables -F
    iptables -X
    iptables -P INPUT ACCEPT
    iptables -P FORWARD ACCEPT
    iptables -P OUTPUT ACCEPT

    echo "Kill switch disabled - all traffic allowed"
}

status_kill_switch() {
    echo "Current iptables rules:"
    iptables -L -v -n
}

case "$ACTION" in
    enable)
        enable_kill_switch
        ;;
    disable)
        disable_kill_switch
        ;;
    status)
        status_kill_switch
        ;;
    *)
        echo "Usage: $0 {enable|disable|status}"
        exit 1
        ;;
esac
