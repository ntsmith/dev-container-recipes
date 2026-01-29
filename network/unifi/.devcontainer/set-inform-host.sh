#!/bin/bash
# Set the UniFi controller inform host for device adoption
# This script runs on container startup

SYSTEM_PROPERTIES="/config/data/system.properties"
INFORM_HOST="192.168.1.248"

# Wait for the data directory to exist
mkdir -p /config/data

# Remove any existing system_ip setting and add the new one
if [ -f "$SYSTEM_PROPERTIES" ]; then
    grep -v "^system_ip=" "$SYSTEM_PROPERTIES" > "${SYSTEM_PROPERTIES}.tmp"
    mv "${SYSTEM_PROPERTIES}.tmp" "$SYSTEM_PROPERTIES"
fi

echo "system_ip=${INFORM_HOST}" >> "$SYSTEM_PROPERTIES"
echo "Inform host set to ${INFORM_HOST}"
