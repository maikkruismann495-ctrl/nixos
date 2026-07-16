current_state=$(nmcli -t -f STATE general status 2>/dev/null || printf 'unknown')
wifi_state=$(nmcli -t -f WIFI general status 2>/dev/null || printf 'unknown')

selection=$(printf '%s\n' \
  "OPEN NMTUI  [network: $current_state]" \
  "WIFI ON      [wifi: $wifi_state]" \
  "WIFI OFF     [wifi: $wifi_state]" \
  'SHOW CONNECTIONS' | rofi -dmenu -i -p 'NETWORK')

case "$selection" in
  'OPEN NMTUI'*)
    exec kitty --class=tva_network --title='NETWORK' -e nmtui
    ;;
  'WIFI ON'*)
    nmcli radio wifi on
    ;;
  'WIFI OFF'*)
    nmcli radio wifi off
    ;;
  'SHOW CONNECTIONS')
    nmcli -f NAME,TYPE,DEVICE connection show --active | rofi -dmenu -p 'ACTIVE CONNECTIONS' >/dev/null
    ;;
  "")
    exit 0
    ;;
  *)
    printf 'Unknown network-menu selection: %s\n' "$selection" >&2
    exit 1
    ;;
esac
