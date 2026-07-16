confirm_action() {
  local action="$1"
  local confirmation

  confirmation=$(printf 'CANCEL\nCONFIRM %s\n' "$action" | rofi -dmenu -i -p 'CONFIRM ACTION')
  [[ "$confirmation" == "CONFIRM $action" ]]
}

selection=$(printf '%s\n' \
  'LOCK' \
  'LOGOUT' \
  'SUSPEND' \
  'REBOOT' \
  'SHUTDOWN' | rofi -dmenu -i -p 'POWER')

case "$selection" in
  LOCK)
    exec tva-lock
    ;;
  LOGOUT)
    confirm_action LOGOUT && i3-msg exit >/dev/null
    ;;
  SUSPEND)
    confirm_action SUSPEND && systemctl suspend
    ;;
  REBOOT)
    confirm_action REBOOT && systemctl reboot
    ;;
  SHUTDOWN)
    confirm_action SHUTDOWN && systemctl poweroff
    ;;
  "")
    exit 0
    ;;
  *)
    printf 'Unknown power-menu selection: %s\n' "$selection" >&2
    exit 1
    ;;
esac
