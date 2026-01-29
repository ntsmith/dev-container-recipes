FROM ubuntu:latest

# Install git
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends git \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Set the default user
USER ubuntu
