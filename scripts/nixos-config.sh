config_directory="${NIXOS_CONFIG_DIR:-/etc/nixos}"
config_file="$config_directory/configuration.nix"

if [[ ! -f "$config_file" ]]; then
  printf 'NixOS configuration not found: %s\n' "$config_file" >&2
  exit 1
fi

exec kitty \
  --class=tva_config \
  --title='NIXOS CONFIGURATION' \
  --directory="$config_directory" \
  -e nvim "$config_file"
