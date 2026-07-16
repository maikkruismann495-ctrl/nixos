# Main entry point for the workstation.
#
# Keep this file deliberately small: hardware remains machine-generated while
# the hand-written system, desktop, programs, theme, and scripts live in modules.
{ ... }:

let
  # Change this once if the primary account is ever renamed.
  primaryUser = "torbenn";
in
{
  imports = [
    ./hardware-configuration.nix
    ./modules/theme.nix
    ./modules/system.nix
    ./modules/desktop.nix
    ./modules/programs.nix
    ./modules/scripts.nix
  ];

  _module.args = {
    inherit primaryUser;
  };

  # Never change this merely because NixOS was upgraded. It controls defaults
  # for stateful services created when this machine was first configured.
  system.stateVersion = "26.05";
}
