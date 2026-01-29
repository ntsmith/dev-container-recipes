# Stoat (Revolt) Dev Container

This recipe provides a full stack environment for **Stoat** (formerly Revolt), an open-source, privacy-friendly chat platform.

## What's Included

- **Stoat Server**: The core backend services for Stoat.
- **Stoat Web Client**: The official web frontend for Stoat.
- **MongoDB**: The database used by Stoat.
- **MinIO**: An S3-compatible object storage server for attachments.
- **App Container**: A separate container for developing bots and other integrations.

## Getting Started

1.  Open this folder in VS Code.
2.  When prompted, click "Reopen in Container".

The dev container attaches to a separate `app` service (Node.js/TypeScript). This container is on the same Docker network as the Stoat services, allowing you to develop bots, clients, or scripts that interact with the local Stoat instance.
