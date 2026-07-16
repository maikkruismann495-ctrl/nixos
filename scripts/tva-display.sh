display_state=$(xrandr --query)

if grep -q '^DisplayPort-0 connected' <<<"$display_state" \
  && grep -q '^HDMI-A-0 connected' <<<"$display_state"; then
  if xrandr \
    --output DisplayPort-0 --mode 1920x1080 --rate 180.00 --primary \
    --output HDMI-A-0 --mode 1920x1080 --rate 74.97 --right-of DisplayPort-0; then
    tva-idle-off
    notify-send 'Display' 'Dual-monitor profile applied.'
    exit 0
  fi
fi

# Connector names can change after a GPU, dock, or kernel update. Falling back
# to auto is safer than leaving the session with no usable display.
xrandr --auto
tva-idle-off
notify-send 'Display' 'Known outputs not found; automatic layout applied.'
