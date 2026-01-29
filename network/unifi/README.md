# UniFi Network Application Dev Container

Self-hosted UniFi Network Application for managing Ubiquiti network devices without a Cloud Key.

## Services

| Service | Port | Description |
|---------|------|-------------|
| UniFi Web UI | 8443 | HTTPS management interface |
| Device Inform | 8080 | Device communication |
| STUN | 3478/udp | NAT traversal |
| Discovery | 10001/udp | Device discovery |
| Speed Test | 6789 | Mobile speed test |

## Quick Start

1. Open this folder in VS Code with Dev Containers extension
2. Wait for containers to start (first run downloads ~1GB)
3. Access UniFi at: https://localhost:8443
4. Complete the setup wizard

## Adopting Your USG and WiFi Station

Since you don't have a Cloud Key, you'll need to set the inform URL on your devices.

### Option 1: During Initial Setup

When setting up the UniFi Network Application for the first time, it will discover devices on your network automatically if they're factory reset.

### Option 2: SSH to Devices (Existing Devices)

For devices already configured with another controller:

```bash
# SSH into your USG or AP (default: ubnt/ubnt for factory reset)
ssh ubnt@<device-ip>

# Set the inform URL to your dev container host
set-inform http://<your-host-ip>:8080/inform
```

Replace `<your-host-ip>` with the IP address of the machine running this dev container.

### Option 3: DHCP Option 43

Configure your DHCP server to send option 43 with your controller URL. This allows automatic adoption.

## Data Persistence

- MongoDB data: `unifi-mongodb-data` volume
- UniFi config: `unifi-config` volume

Data persists across container restarts. To reset, remove the volumes:

```bash
docker volume rm devcontainer_unifi-mongodb-data devcontainer_unifi-config
```

## Default Credentials

- MongoDB: `unifi` / `unifi`
- UniFi: Set during first-time setup wizard

## Troubleshooting

### Devices Not Being Discovered

Ensure the host machine is on the same network/VLAN as your UniFi devices, or configure `set-inform` manually.

### Container Won't Start

Check MongoDB is healthy first:
```bash
docker logs <mongodb-container>
```

### Memory Issues

Adjust `MEM_LIMIT` and `MEM_STARTUP` in docker-compose.yml (values in MB).
