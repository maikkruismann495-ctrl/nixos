export CM_LAUNCHER=rofi
export CM_HISTLENGTH=200

if ! pgrep -u "$USER" -x clipmenud >/dev/null; then
  printf 'clipmenud is not running; start a new i3 session or run clipmenud.\n' >&2
  exit 1
fi

exec clipmenu -i -p 'CLIPBOARD'
