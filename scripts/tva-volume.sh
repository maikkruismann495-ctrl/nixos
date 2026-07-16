action="${1:-}"

case "$action" in
  up)
    wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+
    ;;
  down)
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
    ;;
  mute)
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    ;;
  *)
    printf 'Usage: tva-volume [up|down|mute]\n' >&2
    exit 2
    ;;
esac

volume_output=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
volume_percent=$(awk '{ printf "%.0f%%", $2 * 100 }' <<<"$volume_output")
if [[ "$volume_output" == *'[MUTED]'* ]]; then
  notify-send -h string:x-canonical-private-synchronous:volume 'AUDIO CONTROL' "Muted ($volume_percent)"
else
  notify-send -h string:x-canonical-private-synchronous:volume 'AUDIO CONTROL' "$volume_percent"
fi
