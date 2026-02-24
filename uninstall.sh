#!/bin/sh
# K2-Camera-Fix Uninstaller
# Restores original moonraker webcam.py and removes camera HTML files

set -e

MOONRAKER_CONF="/usr/share/moonraker/moonraker.conf"
WEBCAM_PY="/usr/share/moonraker/components/webcam.py"
FLUIDD_DIR="/usr/share/fluidd"

echo "=== K2-Camera-Fix Uninstaller ==="

if [ ! -d "$FLUIDD_DIR" ]; then
    echo "ERROR: $FLUIDD_DIR not found. This script must run on the K2 Plus."
    exit 1
fi

# Restore webcam.py backup
if [ -f "${WEBCAM_PY}.bak" ]; then
    echo "Restoring original webcam.py..."
    cp "${WEBCAM_PY}.bak" "$WEBCAM_PY"
else
    echo "WARNING: No webcam.py backup found at ${WEBCAM_PY}.bak"
fi

# Restore moonraker.conf backup
if [ -f "${MOONRAKER_CONF}.bak" ]; then
    echo "Restoring original moonraker.conf..."
    cp "${MOONRAKER_CONF}.bak" "$MOONRAKER_CONF"
else
    echo "WARNING: No moonraker.conf backup found at ${MOONRAKER_CONF}.bak"
fi

# Remove HTML files
echo "Removing camera.html and snapshot.html..."
rm -f "$FLUIDD_DIR/camera.html"
rm -f "$FLUIDD_DIR/snapshot.html"

# Restart moonraker
echo "Restarting moonraker..."
/etc/init.d/moonraker restart

echo ""
echo "=== Done! Originals restored. ==="
