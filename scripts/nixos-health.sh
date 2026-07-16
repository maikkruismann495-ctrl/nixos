section() {
  printf '\n== %s ==\n' "$1"
}

section 'FAILED SYSTEM UNITS'
systemctl --failed --no-pager || true

section 'FAILED USER UNITS'
systemctl --user --failed --no-pager || true

section 'RECENT BOOT ERRORS'
journalctl -b -p err -n 20 --no-pager || true

section 'MEMORY AND COMPRESSED SWAP'
free -h
zramctl || true
swapon --show || true

section 'SCHEDULER'
systemctl status scx --no-pager -n 5 || true

section 'ON-DEMAND PERFORMANCE'
gamemoded -s 2>/dev/null || true
systemctl --user list-units --type=scope --no-pager 2>/dev/null | grep -E 'app-|run-' | head -n 10 || true

section 'DESKTOP IDLE POLICY'
if [[ -n "${DISPLAY:-}" ]]; then
  xset q | grep -A 3 -E 'Screen Saver|DPMS' || true
else
  printf 'DISPLAY is not set; run this check inside i3.\n'
fi
if pgrep -a xss-lock; then
  printf 'WARNING: xss-lock is running and may lock automatically.\n'
else
  printf 'No automatic lock daemon detected.\n'
fi

section 'POLYBAR PANELS'
pgrep -a polybar || true

section 'AMD GRAPHICS'
lspci -k | grep -A 3 -E 'VGA|Display|3D' || true

section 'AUDIO'
wpctl status 2>/dev/null | head -n 35 || true

section 'NETWORK'
nmcli -f STATE,CONNECTIVITY general status 2>/dev/null || true
ip -brief address || true

section 'BLUETOOTH'
bluetoothctl show 2>/dev/null | grep -E 'Controller|Powered|Discovering' || true

if [[ -t 0 ]]; then
  printf '\nPress Enter to close the report. '
  read -r _
fi
