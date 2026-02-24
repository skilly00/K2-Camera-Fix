# K2-Camera-Fix

Minimal fix to get the Creality K2 Plus built-in camera working in Fluidd — no replaced packages, no custom builds.

## The Problem

The K2 Plus camera uses WebRTC (port 8000), but Fluidd expects an MJPEG or iframe source configured through Moonraker. The stock Moonraker `webcam.py` on the K2 Plus is missing several fields (`enabled`, `aspect_ratio`, `target_fps_idle`, `icon`) that Fluidd requires, so even if you add a `[webcam]` section to `moonraker.conf`, the camera won't work.

## What This Fix Does

1. **`webcam.py`** — Patched Moonraker webcam component that adds the missing fields to `CAM_FIELDS` and the `WebCam` class. Everything else is stock.
2. **`camera.html`** — WebRTC viewer page that connects to the K2's camera service on port 8000. Served by Fluidd as a static page and loaded via iframe.
3. **`snapshot.html`** — WebRTC single-frame capture for thumbnail/snapshot support.
4. **Config addition** — A `[webcam K2Camera]` section added to `moonraker.conf` using the `iframe` service type.

No Fluidd or Moonraker packages are replaced. The stock Fluidd and Moonraker installations remain intact.

## Requirements

- Creality K2 Plus with SSH enabled
- Stock Fluidd + Moonraker (tested on firmware V1.1.4.11)
- SSH password: `creality_2024` (default)

## Quick Install

From your computer, copy the files to the printer and run the installer:

```bash
# Set your printer IP
PRINTER=192.168.1.155

# Copy repo files to the printer
scp -O camera.html snapshot.html webcam.py install.sh root@$PRINTER:/tmp/k2-camera-fix/

# Run the installer
ssh root@$PRINTER 'sh /tmp/k2-camera-fix/install.sh'
```

If you have `sshpass` installed:

```bash
PRINTER=192.168.1.155

sshpass -p 'creality_2024' ssh -o StrictHostKeyChecking=no root@$PRINTER 'mkdir -p /tmp/k2-camera-fix'
sshpass -p 'creality_2024' scp -O camera.html snapshot.html webcam.py install.sh root@$PRINTER:/tmp/k2-camera-fix/
sshpass -p 'creality_2024' ssh root@$PRINTER 'sh /tmp/k2-camera-fix/install.sh'
```

Then refresh Fluidd in your browser. The camera should appear on the dashboard.

## Manual Install

1. **Backup originals** on the printer:
   ```bash
   cp /usr/share/moonraker/components/webcam.py /usr/share/moonraker/components/webcam.py.bak
   cp /usr/share/moonraker/moonraker.conf /usr/share/moonraker/moonraker.conf.bak
   ```

2. **Copy files** to the printer:
   ```bash
   # From your computer
   scp -O webcam.py root@<PRINTER_IP>:/usr/share/moonraker/components/webcam.py
   scp -O camera.html snapshot.html root@<PRINTER_IP>:/usr/share/fluidd/
   ```

3. **Add webcam config** to `/usr/share/moonraker/moonraker.conf`:
   ```ini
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
   ```

4. **Restart Moonraker**:
   ```bash
   /etc/init.d/moonraker restart
   ```

## Uninstall

Copy `uninstall.sh` to the printer and run it:

```bash
scp -O uninstall.sh root@$PRINTER:/tmp/
ssh root@$PRINTER 'sh /tmp/uninstall.sh'
```

This restores the original `webcam.py` and `moonraker.conf` from backups and removes the HTML files.

## Notes

- Firmware updates from Creality may overwrite the patched `webcam.py` and remove the HTML files. Re-run the installer after updating.
- The camera uses WebRTC with the `webrtc_local` process on port 8000. The HTML pages bridge this to Fluidd via iframe.
- The `scp -O` flag is required because the K2 Plus lacks `sftp-server`.

## Credits

WebRTC HTML pages based on [DnG-Crafts/K2-Camera](https://github.com/DnG-Crafts/K2-Camera). This repo takes a lighter approach — patching only the missing fields instead of replacing the entire Moonraker installation.
