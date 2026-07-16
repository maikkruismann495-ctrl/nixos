# Restart only this user's bar; never touch another user's processes.
pkill -u "$UID" -x polybar 2>/dev/null || true

for _ in {1..20}; do
  pgrep -u "$UID" -x polybar >/dev/null || break
  sleep 0.05
done

monitor=$(polybar --list-monitors 2>/dev/null | awk -F: '/\(primary\)/ { print $1; exit }')
if [[ -z "$monitor" ]]; then
  monitor=$(polybar --list-monitors 2>/dev/null | awk -F: 'NR == 1 { print $1 }')
fi

[[ -n "$monitor" ]] || {
  printf 'Polybar could not find an active monitor.\n' >&2
  exit 1
}

MONITOR="$monitor" polybar --reload tva-left &
MONITOR="$monitor" polybar --reload tva-center &
exec env MONITOR="$monitor" polybar --reload tva-right
