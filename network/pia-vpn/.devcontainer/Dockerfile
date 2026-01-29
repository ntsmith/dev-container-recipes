FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install WireGuard and required tools
RUN apt-get update && apt-get install -y \
    wireguard-tools \
    curl \
    wget \
    jq \
    iptables \
    iproute2 \
    dnsutils \
    iputils-ping \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Create directory for PIA VPN configuration and download CA certificate
RUN mkdir -p /opt/piavpn && \
    curl -sL "https://raw.githubusercontent.com/pia-foss/manual-connections/master/ca.rsa.4096.crt" \
    -o /opt/piavpn/ca.rsa.4096.crt

# Copy scripts
COPY vpn-connect.sh /usr/local/bin/vpn-connect.sh
COPY kill-switch.sh /usr/local/bin/kill-switch.sh
COPY list-servers.sh /usr/local/bin/list-servers.sh

RUN chmod +x /usr/local/bin/*.sh

