#!/bin/bash
# OCBM.WORK - Samsung C480W on Linux (experimental, not yet tested with a real printer on Linux).
# USB:   linux/install.sh
# Wi-Fi: linux/install.sh 192.168.1.50   (adds the printer only)
set -euo pipefail
HOST="${1:-}"
PPD="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/ppd/Samsung_C480W.ppd"
[ -f "$PPD" ] || { echo "Missing file: $PPD"; exit 1; }
if [ -n "$HOST" ] && ! [[ "$HOST" =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ ]]; then
  echo "This is not a valid printer address."; exit 1
fi
ROOT=()
[ "$(id -u)" -eq 0 ] || ROOT=(sudo)

if command -v apt-get >/dev/null; then
  "${ROOT[@]}" apt-get update
  "${ROOT[@]}" apt-get install -y cups cups-client cups-filters sane-utils simple-scan
elif command -v dnf >/dev/null; then
  "${ROOT[@]}" dnf install -y cups cups-client cups-filters sane-backends sane-backends-drivers-scanners simple-scan
elif command -v pacman >/dev/null; then
  "${ROOT[@]}" pacman -S --needed --noconfirm cups cups-filters ghostscript sane simple-scan
else
  echo "Unknown distribution. Please install CUPS, cups-filters, SANE and simple-scan first."
fi
if command -v systemctl >/dev/null; then "${ROOT[@]}" systemctl enable --now cups; fi

if [ -n "$HOST" ]; then
  URI="socket://$HOST:9100"; QUEUE="Samsung_C480W_WLAN"
else
  URI="$("${ROOT[@]}" lpinfo -v | awk '$2 ~ /^usb:\/\/Samsung\/C48x/ && !found {print $2; found = 1}')"; QUEUE="Samsung_C480W_USB"
  [ -n "$URI" ] || { echo "No printer found. Is it switched on and connected by USB?"; exit 1; }
fi
"${ROOT[@]}" lpadmin -p "$QUEUE" -E -v "$URI" -P "$PPD" -D "Samsung C480W" -o printer-is-shared=false
echo "Printer added: $QUEUE"
if [ -z "$HOST" ]; then
  if [[ "$(scanimage -L 2>/dev/null || true)" == *xerox_mfp* ]]; then
    echo "Scanner found. Open the app 'Document Scanner' (simple-scan) to scan."
  else
    echo "Scanner not found. Unplug the USB cable, plug it in again and open 'Document Scanner'."
  fi
fi
