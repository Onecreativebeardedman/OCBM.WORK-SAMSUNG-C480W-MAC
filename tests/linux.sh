#!/bin/bash
# Checks linux/install.sh with simulated system commands. Changes nothing on this computer.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
WORK="$(mktemp -d "${TMPDIR:-/tmp}/c480w-linux.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
mkdir "$WORK/bin"
for tool in bash dirname awk grep id; do ln -s "$(command -v $tool)" "$WORK/bin/$tool"; done
fake() { printf '#!/bin/bash\n%s\n' "$2" >"$WORK/bin/$1"; chmod +x "$WORK/bin/$1"; }
fake sudo 'exec "$@"'
fake apt-get "echo \"apt-get \$*\" >>'$WORK/log'"
fake systemctl 'exit 0'
fake lpadmin "echo \"lpadmin \$*\" >>'$WORK/log'"
fake scanimage "echo \"device 'xerox_mfp:libusb:001:004' is a Samsung C48x Series\""
run() { PATH="$WORK/bin" linux/install.sh "$@"; }
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; exit 1; fi; }
fake lpinfo 'echo "network socket"; echo "direct usb://Samsung/C48x%20Series?serial=X1&interface=1"'
OUT="$(run)"
check "USB queue" "grep -q -- '-p Samsung_C480W_USB -E -v usb://Samsung/C48x%20Series?serial=X1&interface=1 -P' '$WORK/log'"
check "scanner reported" "[[ \"\$OUT\" == *'Scanner found'* ]]"
run 192.168.1.50 >/dev/null
check "Wi-Fi queue" "grep -q -- '-p Samsung_C480W_WLAN -E -v socket://192.168.1.50:9100' '$WORK/log'"
check "invalid address is refused" "! run 'a b;c' >/dev/null"
fake lpinfo 'echo "network socket"'
check "missing printer is reported" "! run >/dev/null"
