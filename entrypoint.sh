#!/bin/bash
set -e

echo "--- Starting Docker VM Lab ---"

# 1. Set VNC Password
# Create the .vnc directory if it doesn't exist
mkdir -p ~/.vnc
# Feed the password into vncpasswd command
echo "$VNC_PASSWORD" | vncpasswd -f > ~/.vnc/passwd
chmod 600 ~/.vnc/passwd

# 2. Start VNC Server (The Desktop Display)
# :1 means Display 1. -geometry sets the size.
echo "--- Starting VNC Server on :1 ($RESOLUTION) ---"
vncserver :1 -geometry $RESOLUTION -depth 24 -localhost no

# 3. Start noVNC (The Web Bridge)
# This bridges the VNC server (port 5901) to the Web (port 6080)
echo "--- Starting noVNC on port 6080 ---"
# We use websockify to wrap the VNC stream
# The --web points to the static files installed by the 'novnc' package
websockify --web=/usr/share/novnc/ 6080 localhost:5901 &

# 4. Keep Container Alive
echo "--- System Ready. Access via http://localhost:6080 ---"
tail -f /dev/null