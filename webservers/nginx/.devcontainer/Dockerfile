FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y curl wget git && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
