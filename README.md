# Docker Nested Virtualization

A remote Ubuntu XFCE desktop, running inside a Docker container, accessible from any browser via noVNC — with a full QEMU virtual machine booted **inside** that container. VM-in-container-in-host, all reachable over HTTP.

> Course project for Operating Systems, K. N. Toosi University of Technology — Dept. of Computer Engineering.
> **Report:** [Document.pdf](Document.pdf) (Persian)

<p align="center">
  <img src="assets/desktop-screenshot.png" alt="Ubuntu XFCE desktop in the browser via noVNC" width="800">
</p>

## What this is

Running a full virtual machine as a "throwaway" single-purpose service is expensive compared to a container. This project explores **nested virtualization**: packaging a complete VM stack (QEMU + a guest OS) inside a Docker container, then exposing the container's own desktop — including the VM window — through a web-based graphical interface. No VNC client, no X forwarding, nothing to install on the host beyond a browser.

```
Host machine
└── Docker container (Ubuntu 22.04 + XFCE)
    ├── TigerVNC server ──▶ websockify ──▶ noVNC ──▶ http://localhost:6080
    └── QEMU/KVM
        └── SliTaz guest OS (nested VM)
```

## Features

- **One command to launch** — `docker run` gets you a full desktop environment, no local display server required.
- **Browser-based access** — noVNC serves the desktop over plain HTTP/WebSocket; works from any device on the network.
- **Nested VM** — an interactive launcher boots a [SliTaz](https://www.slitaz.org/) guest under QEMU, right inside the container's desktop.
- **Two boot modes** — run the guest live from the ISO, or boot from a persisted `qcow2` disk.
- **Persistent storage** — the guest's disk lives on a host-mounted volume, so state survives container restarts.

## Repository layout

| Path | Purpose |
|---|---|
| `Dockerfile` | Builds the Ubuntu 22.04 + XFCE + TigerVNC + noVNC + QEMU image |
| `entrypoint.sh` | Container entrypoint — starts the VNC server and the noVNC/websockify bridge |
| `run-vm.sh` | Runs *inside* the container desktop — interactive launcher for the nested QEMU/SliTaz VM |
| `run-container.example.sh` | Example `docker run` invocation with the required flags and volume mount |
| `DiskHolder/` | Host-mounted volume for the guest's ISO and persisted `qcow2` disk (not tracked in git — see below) |
| `Document.pdf` | Full project report: motivation, architecture, implementation, and evaluation |
| `assets/` | Screenshots used in this README |

## Getting started

### Prerequisites

- Docker, with the host's CPU exposing virtualization extensions (Intel VT-x / AMD-V) for `qemu-system-x86_64` to run at a usable speed.
- A SliTaz ISO. Download one from the [official SliTaz mirrors](https://www.slitaz.org/en/get/) and place it at `DiskHolder/slitaz.iso`.

### 1. Build the image

```bash
docker build -t ubuntu-desktop-lab .
```

### 2. Run the container

```bash
mkdir -p ~/docker-vm-lab/DiskHolder
cp /path/to/slitaz.iso ~/docker-vm-lab/DiskHolder/

docker run -d \
  --name desktop-test \
  --privileged \
  -e RESOLUTION=1920x1080 \
  --shm-size=512m \
  -p 6080:6080 \
  -v ~/docker-vm-lab/DiskHolder:/data \
  ubuntu-desktop-lab
```

See [`run-container.example.sh`](run-container.example.sh) for the reference command.

> `--privileged` is required so QEMU inside the container can access `/dev/kvm` on the host for hardware-accelerated nested virtualization.

### 3. Open the desktop

Navigate to **http://localhost:6080** and connect with the VNC password `vmlab` (set via the `VNC_PASSWORD` environment variable).

<p align="center">
  <img src="assets/terminal-menu.png" alt="run-vm.sh interactive launcher menu" width="600">
</p>

### 4. Boot the nested VM

Open a terminal on the desktop and run:

```bash
./run-vm.sh
```

Choose **1) Live Mode** to boot straight from the ISO, or **2) Disk Mode** to boot from (or create) a persisted 10GB `qcow2` disk at `/data/vm-disk.qcow2`.

<p align="center">
  <img src="assets/guest-vm.png" alt="SliTaz guest OS running under QEMU inside the container desktop" width="800">
</p>

### 5. Persistence

Because `/data` is a bind mount to the host's `DiskHolder/` directory, the guest's disk image survives container restarts — changes made inside the nested VM in Disk Mode are preserved across sessions.

<p align="center">
  <img src="assets/persistence.png" alt="Persisted vm-disk.qcow2 in the host DiskHolder directory" width="500">
</p>

## Configuration

| Variable | Default | Description |
|---|---|---|
| `RESOLUTION` | `1280x720` | VNC/desktop screen resolution |
| `VNC_PASSWORD` | `vmlab` | Password required to connect over noVNC |

## Notes

- `DiskHolder/*.iso` and `DiskHolder/*.qcow2` are gitignored — these are large, downloadable/generated binary artifacts, not source. Supply your own ISO as described above.
- Full architecture, design rationale, and evaluation results are documented in [`Document.pdf`](Document.pdf).
