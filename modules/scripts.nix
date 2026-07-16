# Package the readable shell sources in ../scripts with explicit dependencies.
{ pkgs, ... }:

let
  mkScript = name: runtimeInputs:
    pkgs.writeShellApplication {
      inherit name runtimeInputs;
      text = builtins.readFile (../scripts + "/${name}.sh");
    };

  scripts = rec {
    tvaIdleOff = mkScript "tva-idle-off" [ pkgs.xorg.xset ];

    tvaBuild = mkScript "tva-build" [
      pkgs.coreutils
      pkgs.systemd
    ];

    tvaDev = mkScript "tva-dev" [
      pkgs.bash
      pkgs.coreutils
      pkgs.direnv
      pkgs.findutils
      pkgs.gnugrep
      pkgs.kitty
      pkgs.libnotify
      pkgs.nix
      pkgs.rofi
      pkgs.vscode
      pkgs.yad
    ];

    tvaLock = mkScript "tva-lock" [
      pkgs.coreutils
      pkgs.i3lock-color
    ];

    tvaPower = mkScript "tva-power" [
      pkgs.i3
      pkgs.rofi
      pkgs.systemd
      tvaLock
    ];

    tvaKeys = mkScript "tva-keys" [ pkgs.rofi ];

    tvaClipboard = mkScript "tva-clipboard" [
      pkgs.clipmenu
      pkgs.procps
      pkgs.rofi
      pkgs.xclip
    ];

    tvaNetwork = mkScript "tva-network" [
      pkgs.kitty
      pkgs.networkmanager
      pkgs.rofi
    ];

    tvaBluetooth = mkScript "tva-bluetooth" [
      pkgs.bluez
      pkgs.coreutils
      pkgs.gawk
      pkgs.gnugrep
      pkgs.libnotify
      pkgs.rofi
    ];

    tvaShot = mkScript "tva-shot" [
      pkgs.flameshot
      pkgs.libnotify
    ];

    tvaVolume = mkScript "tva-volume" [
      pkgs.gawk
      pkgs.libnotify
      pkgs.wireplumber
    ];

    tvaBrightness = mkScript "tva-brightness" [
      pkgs.brightnessctl
      pkgs.coreutils
      pkgs.libnotify
    ];

    tvaDisplay = mkScript "tva-display" [
      pkgs.gnugrep
      pkgs.libnotify
      pkgs.xrandr
      tvaIdleOff
    ];

    tvaWallpaper = mkScript "tva-wallpaper" [
      pkgs.coreutils
      pkgs.feh
    ];

    tvaPolybar = mkScript "tva-polybar" [
      pkgs.coreutils
      pkgs.gawk
      pkgs.polybar
      pkgs.procps
    ];

    tvaScratchpad = mkScript "tva-scratchpad" [
      pkgs.btop
      pkgs.i3
      pkgs.jq
      pkgs.kitty
      pkgs.lazygit
      pkgs.ncspot
      pkgs.neovim
      pkgs.python3
      pkgs.tmux
    ];

    nixosConfig = mkScript "nixos-config" [
      pkgs.coreutils
      pkgs.kitty
      pkgs.neovim
    ];

    nixosRebuildSafe = mkScript "nixos-rebuild-safe" [
      pkgs.coreutils
      pkgs.nix
      pkgs.sudo
    ];

    nixosHealth = mkScript "nixos-health" [
      pkgs.bluez
      pkgs.coreutils
      pkgs.gamemode
      pkgs.gnugrep
      pkgs.iproute2
      pkgs.networkmanager
      pkgs.pciutils
      pkgs.procps
      pkgs.systemd
      pkgs.util-linux
      pkgs.wireplumber
      pkgs.xorg.xset
    ];
  };
in
{
  environment.systemPackages = builtins.attrValues scripts;
}
