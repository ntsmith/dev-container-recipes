# PIA VPN Dev Container

A dev container that routes all network traffic through Private Internet Access VPN using WireGuard. Includes a kill switch to prevent any traffic leaking outside the VPN tunnel.

## Features

- **WireGuard**: Modern, fast, and secure VPN protocol with proper certificate verification
- **Certificate Verification**: All API calls verify HTTPS certificates (best practices)
- **Kill Switch**: iptables rules block all traffic except through VPN
- **Server Selection**: Easy server selection via environment variable
- **Credential Security**: Credentials stored in `.env` file excluded from git
- **Up-to-date**: Uses PIA's latest WireGuard API and configurations

## Setup

1. **Copy the example environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` with your PIA account credentials:**
   ```
   PIA_USER=your_email@example.com
   PIA_PASS=your_password
   VPN_SERVER=us_west
   ```

3. **Open in VS Code** and select "Reopen in Container"

The container automatically authenticates with PIA's API at startup to get a session token, generates WireGuard keys, and establishes a secure connection with full certificate verification.

## Selecting a VPN Server

To see available servers, run inside the container:
```bash
list-servers.sh
```

Common server options (use exact region ID):
- `us_california` - US California
- `us_new_york_city` - US New York
- `us_east` - US East
- `us_west` - US West
- `uk_london` - UK London
- `ca_toronto` - Canada Toronto
- `de_berlin` - Germany Berlin
- `nl_amsterdam` - Netherlands Amsterdam
- `au_sydney` - Australia Sydney

Note: The script automatically maps some old region names to new ones for compatibility.

Set your preferred server in `.env`:
```
VPN_SERVER=us_california
```

## Manual VPN Control

```bash
# Reconnect to VPN
vpn-connect.sh

# Check kill switch status
kill-switch.sh status

# Temporarily disable kill switch (allows non-VPN traffic)
kill-switch.sh disable

# Re-enable kill switch
kill-switch.sh enable

# Check VPN connection
curl https://ipinfo.io

# View WireGuard status
wg show pia
```

## How the Kill Switch Works

The kill switch uses iptables to:
1. Drop all INPUT and OUTPUT traffic by default
2. Allow traffic only through `pia` interface (WireGuard VPN tunnel)
3. Allow initial WireGuard connection to PIA servers (UDP ports 1280-1390)
4. Allow loopback and established connections

If the VPN disconnects, all internet traffic is blocked until reconnection.

## Security & Certificate Verification

This implementation follows security best practices:

- **Full HTTPS Certificate Verification**: All API calls to PIA use HTTPS with certificate verification enabled (curl's default behavior)
- **WireGuard Cryptographic Authentication**: WireGuard uses public key cryptography for peer authentication
- **No Certificate Bypassing**: Unlike some implementations, this does NOT disable certificate verification
- **Secure Key Generation**: WireGuard keys are generated locally and registered securely with PIA
- **Modern Protocol**: WireGuard is more secure and auditable than older VPN protocols

The authentication flow:
1. Authenticate with PIA API over verified HTTPS → get token
2. Fetch server list over verified HTTPS → get WireGuard server details
3. Register WireGuard public key over verified HTTPS → get server public key
4. Establish WireGuard tunnel using cryptographic key exchange
