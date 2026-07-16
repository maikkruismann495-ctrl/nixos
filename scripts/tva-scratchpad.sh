scratchpad="${1:-}"

case "$scratchpad" in
  term)
    window_class='tva_scratch_term'
    window_title='TERMINAL'
    command_to_run=(tmux new -A -s scratch)
    ;;
  python)
    window_class='tva_scratch_python'
    window_title='PYTHON'
    command_to_run=(python3)
    ;;
  btop)
    window_class='tva_scratch_btop'
    window_title='SYSTEM MONITOR'
    command_to_run=(btop)
    ;;
  git)
    window_class='tva_scratch_git'
    window_title='GIT'
    command_to_run=(lazygit)
    ;;
  nvim)
    window_class='tva_scratch_nvim'
    window_title='EDITOR'
    command_to_run=(nvim)
    ;;
  music)
    window_class='tva_scratch_music'
    window_title='MUSIC'
    command_to_run=(ncspot)
    ;;
  *)
    printf 'Usage: tva-scratchpad [term|python|btop|git|nvim|music]\n' >&2
    exit 2
    ;;
esac

if i3-msg -t get_tree \
  | jq -e --arg window_class "$window_class" \
      '.. | objects | select(.window_properties? != null) | select(.window_properties.class == $window_class)' \
      >/dev/null; then
  i3-msg "[class=\"$window_class\"] scratchpad show" >/dev/null
else
  exec kitty --class="$window_class" --title="$window_title" -e "${command_to_run[@]}"
fi
