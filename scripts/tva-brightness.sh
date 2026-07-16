action="${1:-}"

if ! brightnessctl --list >/dev/null 2>&1; then
  notify-send -u critical 'DISPLAY CONTROL' 'No brightness device is available.'
  exit 1
fi

case "$action" in
  up)
    brightnessctl set 5%+ >/dev/null
    ;;
  down)
    brightnessctl set 5%- >/dev/null
    ;;
  *)
    printf 'Usage: tva-brightness [up|down]\n' >&2
    exit 2
    ;;
esac

brightness_percent=$(brightnessctl -m | cut -d, -f4)
notify-send -h string:x-canonical-private-synchronous:brightness 'DISPLAY CONTROL' "$brightness_percent"
