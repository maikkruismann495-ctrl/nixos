if [[ -z "${DISPLAY:-}" ]]; then
  exit 0
fi

# X11 has three independent blanking mechanisms. Disable all of them so i3
# never locks or powers down a monitor on its own.
xset s off
xset -dpms
xset s noblank
