config_file="${NIXOS_CONFIG_FILE:-/etc/nixos/configuration.nix}"

if [[ ! -f "$config_file" ]]; then
  printf 'NixOS configuration not found: %s\n' "$config_file" >&2
  exit 1
fi

if ! command -v nixos-rebuild >/dev/null 2>&1; then
  printf 'nixos-rebuild is unavailable. Run this script on the NixOS machine.\n' >&2
  exit 1
fi

printf '\n== NIXOS CONFIGURATION VALIDATION ==\n'
if ! sudo nixos-rebuild dry-build -I "nixos-config=$config_file"; then
  printf '\nValidation failed. The running generation was not changed.\n' >&2
  exit 1
fi

printf '\nDry build succeeded. Activate this generation now? [y/N] '
read -r confirmation
if [[ ! "$confirmation" =~ ^[Yy]$ ]]; then
  printf 'Activation cancelled.\n'
  exit 0
fi

printf '\n== ACTIVATING NEW GENERATION ==\n'
if sudo nixos-rebuild switch -I "nixos-config=$config_file"; then
  printf '\nRebuild succeeded. Roll back with: sudo nixos-rebuild switch --rollback\n'
else
  printf '\nActivation failed. Review the output above; the prior generation remains available.\n' >&2
  exit 1
fi
