FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    curl \
    jq \
    git \
    ca-certificates \
    openssh-client \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
