# Use Ubuntu 22.04 as the base image
FROM ubuntu:22.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Update and install required packages
RUN apt-get update && \
    apt-get install -y \
        curl \
        unzip \
        sudo \
        git \
        build-essential \
        qemu-system-x86 \
        qemu-utils \
        qemu-kvm \
        ca-certificates \
        software-properties-common \
        lsb-release \
        python3 python3-pip python3-venv \
        php-cli php-zip php-xml php-mbstring php-curl php-gd \
        ruby-full \
        openjdk-17-jdk \
        maven gradle \
        && apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# --- Install Docker CLI ---
RUN curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu jammy stable" \
      > /etc/apt/sources.list.d/docker.list && \
    apt-get update && apt-get install -y docker-ce-cli && \
    rm -rf /var/lib/apt/lists/*

# --- Install Go ---
RUN curl -OL https://go.dev/dl/go1.22.0.linux-amd64.tar.gz && \
    tar -C /usr/local -xzf go1.22.0.linux-amd64.tar.gz && \
    rm go1.22.0.linux-amd64.tar.gz
ENV PATH="$PATH:/usr/local/go/bin"

# --- Install Rust ---
RUN curl https://sh.rustup.rs -sSf | \
    su root -c "sh -s -- -y"
ENV PATH="/root/.cargo/bin:${PATH}"

# Optional: Create a non-root user with sudo access
RUN useradd -m dev && \
    echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Install Node.js (for Code Server)
RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get update && apt-get install -y nodejs && \
    npm install -g yarn pnpm

# Install Code Server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Expose Code Server port
EXPOSE 8080

# Switch to non-root user
USER dev
WORKDIR /home/dev

# Create default workspace
RUN mkdir -p /home/dev/workspace

# Start Code Server
CMD ["code-server", "--auth", "none", "--host", "0.0.0.0", "--bind-addr", "0.0.0.0:8080", "/home/dev/workspace"]
