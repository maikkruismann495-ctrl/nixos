wallpaper_file="${TVA_WALLPAPER:-/etc/nixos/assets/tva-crt-blockfield-wallpaper.png}"

if [[ ! -f "$wallpaper_file" ]]; then
  printf 'Wallpaper not found: %s\n' "$wallpaper_file" >&2
  exit 1
fi

exec feh --no-fehbg --bg-fill "$wallpaper_file"
