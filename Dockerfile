# Base Image
FROM ubuntu:22.04

# Metadata
LABEL maintainer="docker-vm-lab"
LABEL description="Ubuntu Desktop in Docker with noVNC"

# Prevent interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# 1. Install System Dependencies
RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    tigervnc-standalone-server \
    novnc \
    websockify \
    net-tools \
    curl \
    vim \
    dbus-x11 \
    qemu-system-x86 \
    qemu-utils \
    ovmf \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# 2. Force Terminal Default
RUN update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/bin/xfce4-terminal 50 \
    && update-alternatives --set x-terminal-emulator /usr/bin/xfce4-terminal

# 3. Configure noVNC
RUN ln -s /usr/share/novnc/vnc.html /usr/share/novnc/index.html

# 4. Environment Config
ENV RESOLUTION=1280x720
ENV VNC_PASSWORD=vmlab
WORKDIR /root

COPY entrypoint.sh /usr/local/bin/

COPY run-vm.sh /root/run-vm.sh

RUN chmod +x /usr/local/bin/entrypoint.sh
RUN chmod +x /root/run-vm.sh
# ---------------------------------

# 6. Expose Port
EXPOSE 6080

# 7. Start
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]