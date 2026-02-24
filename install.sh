#!/bin/sh
# K2-Camera-Fix Installer
# Adds webcam support to Fluidd on the Creality K2 Plus
#
# Usage: ssh root@<printer-ip> 'sh -s' < install.sh
#    or: copy files manually (see README.md)

set -e

PRINTER_IP="${1:-localhost}"
MOONRAKER_CONF="/usr/share/moonraker/moonraker.conf"
WEBCAM_PY="/usr/share/moonraker/components/webcam.py"
FLUIDD_DIR="/usr/share/fluidd"

echo "=== K2-Camera-Fix Installer ==="

# Check we're running on the printer
if [ ! -d "$FLUIDD_DIR" ]; then
    echo "ERROR: $FLUIDD_DIR not found. This script must run on the K2 Plus."
    exit 1
fi

# Backup originals
if [ ! -f "${WEBCAM_PY}.bak" ]; then
    echo "Backing up original webcam.py..."
    cp "$WEBCAM_PY" "${WEBCAM_PY}.bak"
fi

if [ ! -f "${MOONRAKER_CONF}.bak" ]; then
    echo "Backing up original moonraker.conf..."
    cp "$MOONRAKER_CONF" "${MOONRAKER_CONF}.bak"
fi

# Determine script directory (works when piped or run directly)
SCRIPT_DIR="$(cd "$(dirname "$0" 2>/dev/null)" && pwd 2>/dev/null)" || SCRIPT_DIR=""

install_file() {
    local src_name="$1"
    local dest="$2"

    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$src_name" ]; then
        cp "$SCRIPT_DIR/$src_name" "$dest"
    elif [ -f "/tmp/k2-camera-fix/$src_name" ]; then
        cp "/tmp/k2-camera-fix/$src_name" "$dest"
    else
        echo "ERROR: Cannot find $src_name"
        echo "Copy the repo files to /tmp/k2-camera-fix/ on the printer first."
        exit 1
    fi
}

# Install patched webcam.py
echo "Installing patched webcam.py..."
install_file "webcam.py" "$WEBCAM_PY"

# Install WebRTC HTML pages
echo "Installing camera.html..."
install_file "camera.html" "$FLUIDD_DIR/camera.html"

echo "Installing snapshot.html..."
install_file "snapshot.html" "$FLUIDD_DIR/snapshot.html"

# Add webcam config if not already present
if grep -q "\[webcam" "$MOONRAKER_CONF" 2>/dev/null; then
    echo "Webcam section already exists in moonraker.conf, skipping."
else
    echo "Adding webcam config to moonraker.conf..."
    cat >> "$MOONRAKER_CONF" << 'EOF'

[webcam K2Camera]
location: printer
service: iframe
target_fps: 15
target_fps_idle: 5
stream_url: /camera.html
snapshot_url: /snapshot.html
flip_horizontal: False
flip_vertical: False
rotation: 0
aspect_ratio: 16:9
icon: mdi-webcam
enabled: True
EOF
fi

# Restart moonraker
echo "Restarting moonraker..."
/etc/init.d/moonraker restart

echo ""
echo "=== Done! ==="
echo "Refresh Fluidd in your browser. The camera should appear on the dashboard."
