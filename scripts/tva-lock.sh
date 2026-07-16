wallpaper_file="${TVA_WALLPAPER:-/etc/nixos/assets/tva-crt-blockfield-wallpaper.png}"

image_arguments=()
if [[ -f "$wallpaper_file" ]]; then
  image_arguments=(--image="$wallpaper_file" --fill)
fi

exec i3lock-color \
  "${image_arguments[@]}" \
  --color=0e0a08 \
  --clock \
  --indicator \
  --inside-color=18110ddd \
  --ring-color=594339ff \
  --insidever-color=18110dee \
  --ringver-color=d7a15dff \
  --insidewrong-color=18110dee \
  --ringwrong-color=a84d3aff \
  --keyhl-color=c8792cff \
  --bshl-color=a84d3aff \
  --separator-color=00000000 \
  --time-color=d2bea0ff \
  --date-color=9f825eff \
  --layout-color=d7a15dff \
  --verif-color=d2bea0ff \
  --wrong-color=a84d3aff \
  --time-str='%H:%M' \
  --date-str='%Y-%m-%d' \
  --verif-text='checking' \
  --wrong-text='incorrect' \
  --noinput-text='' \
  --radius=76 \
  --ring-width=4 \
  --ignore-empty-password \
  --show-failed-attempts
