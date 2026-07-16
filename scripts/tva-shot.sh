mode="${1:-region}"

case "$mode" in
  full)
    flameshot full --clipboard
    notify-send 'Screenshot' 'Full screen copied to the clipboard.'
    ;;
  region)
    flameshot gui
    ;;
  *)
    printf 'Usage: tva-shot [full|region]\n' >&2
    exit 2
    ;;
esac
