# Use Ubuntu 24.04 as the foundation
FROM ubuntu:24.04

# Avoid prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# 1. Install system essentials and Intel repository keys
RUN apt-get update && apt-get install -y \
    curl \
    gpg-agent \
    software-properties-common \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# 2. Configure Intel Graphics and oneAPI Repositories
RUN curl -fsSL https://repositories.intel.com/gpu/intel-graphics.key | gpg --dearmor | tee /usr/share/keyrings/intel-graphics.gpg > /dev/null \
    && echo "deb [signed-by=/usr/share/keyrings/intel-graphics.gpg arch=amd64] https://repositories.intel.com/gpu/ubuntu noble unified" > /etc/apt/sources.list.d/intel-graphics.list

# 3. Install Intel Compute Runtimes (Level Zero is key for Arc)
RUN apt-get update && apt-get install -y \
    intel-opencl-icd \
    libze-intel-gpu1 \
    libze1 \
    intel-gpu-tools \
    zstd \
    sudo \
    && rm -rf /var/lib/apt/lists/* \
    # render
    && usermod -aG sudo,video ubuntu \
    && echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu
RUN curl -fsSL https://ollama.com/install.sh | sh
# 4. Install Ollama library for Python
RUN pip3 install --break-system-packages ollama streamlit

# Pre-pull Gemma 3 (4B) so it is ready for the user
USER ubuntu
RUN nohup bash -c "ollama serve &" && sleep 5 && ollama pull gemma3:4b && pkill ollama

WORKDIR /workspace
