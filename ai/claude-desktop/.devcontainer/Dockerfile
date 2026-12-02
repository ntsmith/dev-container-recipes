FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install baseline runtime libraries, curl, and sudo
RUN apt-get update && apt-get install -y \
    curl \
    gnupg \
    ca-certificates \
    sudo \
    libasound2t64 \
    libgl1-mesa-dri \
    libglx-mesa0 \
    libnspr4 \
    libnss3 \
    git \
    xterm \
    && rm -rf /var/lib/apt/lists/*

# Ubuntu 24.04's image already ships a non-root "ubuntu" user at uid 1000;
# just make sure it has passwordless sudo for the devcontainer tooling.
RUN echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu

# Set up Anthropic's official APT repository and install claude-desktop
RUN curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc \
    && echo "deb [signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | tee /etc/apt/sources.list.d/claude-desktop.list \
    && apt-get update \
    && apt-get install -y claude-desktop \
    && rm -rf /var/lib/apt/lists/*

# The desktop-lite feature (installed below) wires its Fluxbox "Terminal" menu
# entry to tilix, which needs a D-Bus session that isn't running in this
# Xvnc-only container and fails silently. Pre-seed the menu with a working
# xterm entry and a direct launcher; the feature only writes this file if it
# doesn't already exist, so this version is kept.
RUN mkdir -p /home/ubuntu/.fluxbox && \
    printf '%s\n' \
      '[begin] (  Application Menu  )' \
      '    [exec] (Terminal) { xterm } <>' \
      '    [exec] (Claude Desktop) { claude-desktop } <>' \
      '    [exec] (File Manager) { nautilus ~ } <>' \
      '    [exec] (Text Editor) { mousepad } <>' \
      '    [exec] (Web Browser) { x-www-browser --disable-dev-shm-usage } <>' \
      '    [config] (Configuration)' \
      '    [workspaces] (Workspaces)' \
      '[end]' > /home/ubuntu/.fluxbox/menu && \
    chown -R ubuntu:ubuntu /home/ubuntu/.fluxbox