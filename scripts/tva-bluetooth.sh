if [[ "${1:-}" == 'status' ]]; then
  if ! bluetoothctl list 2>/dev/null | grep -q '^Controller '; then
    printf 'BT --\n'
  elif bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
    printf 'BT ON\n'
  else
    printf 'BT OFF\n'
  fi
  exit 0
fi

if ! bluetoothctl list | grep -q '^Controller '; then
  notify-send 'Bluetooth' 'No Bluetooth controller was detected.'
  exit 1
fi

if ! bluetoothctl show | grep -q 'Powered: yes'; then
  bluetoothctl power on >/dev/null
fi

choose_device() {
  local source_command="$1"
  local prompt="$2"
  local selected

  if [[ "$source_command" == "paired" ]]; then
    selected=$(bluetoothctl paired-devices | rofi -dmenu -i -p "$prompt")
  else
    selected=$(bluetoothctl devices | rofi -dmenu -i -p "$prompt")
  fi

  [[ -n "$selected" ]] || return 1
  awk '{ print $2 }' <<<"$selected"
}

selection=$(printf '%s\n' \
  'SCAN FOR DEVICES' \
  'CONNECT DEVICE' \
  'DISCONNECT DEVICE' \
  'POWER OFF ADAPTER' | rofi -dmenu -i -p 'BLUETOOTH')

case "$selection" in
  'SCAN FOR DEVICES')
    notify-send 'Bluetooth' 'Scanning for eight seconds...'
    bluetoothctl --timeout 8 scan on >/dev/null || true
    notify-send 'Bluetooth' 'Scan complete.'
    ;;
  'CONNECT DEVICE')
    bluetoothctl --timeout 8 scan on >/dev/null || true
    if mac_address=$(choose_device all 'CONNECT DEVICE'); then
      bluetoothctl trust "$mac_address" >/dev/null
      if bluetoothctl connect "$mac_address"; then
        notify-send 'Bluetooth' "Connected: $mac_address"
      else
        notify-send -u critical 'Bluetooth' "Connection failed: $mac_address"
        exit 1
      fi
    fi
    ;;
  'DISCONNECT DEVICE')
    if mac_address=$(choose_device paired 'DISCONNECT DEVICE'); then
      bluetoothctl disconnect "$mac_address" >/dev/null
      notify-send 'Bluetooth' "Disconnected: $mac_address"
    fi
    ;;
  'POWER OFF ADAPTER')
    bluetoothctl power off >/dev/null
    notify-send 'Bluetooth' 'Adapter powered off.'
    ;;
  "")
    exit 0
    ;;
  *)
    printf 'Unknown Bluetooth-menu selection: %s\n' "$selection" >&2
    exit 1
    ;;
esac
