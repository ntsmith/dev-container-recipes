FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y curl wget git apache2-utils && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
