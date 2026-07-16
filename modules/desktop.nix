# X11/i3 desktop services and system-wide desktop integration.
{ pkgs, ... }:

{
  services.xserver = {
    enable = true;
    desktopManager.xterm.enable = false;
    videoDrivers = [ "amdgpu" ];
    autoRepeatDelay = 400;
    autoRepeatInterval = 35;

    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        autotiling
        i3lock-color
      ];
    };

    xkb = {
      layout = "de";
      variant = "";
      options = "caps:none";
    };

    # Retain the working AMD X11 tear-free setting. Picom also provides vsync.
    deviceSection = ''
      Option "TearFree" "true"
    '';
  };

  console.keyMap = "de";

  services.libinput = {
    enable = true;
    mouse = {
      accelProfile = "flat";
      accelSpeed = "0";
    };
  };

  services.displayManager.ly = {
    enable = true;
    settings = {
      clock = "%Y-%m-%d  %H:%M";
      numlock = true;
      hide_borders = false;
      bg = 0;
      fg = 7;
      border_fg = 3;
    };
  };
  services.displayManager.defaultSession = "none+i3";

  qt = {
    enable = true;
    platformTheme = "gtk2";
    style = "adwaita-dark";
  };

  fonts = {
    packages = with pkgs; [
      ibm-plex
      inter
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel.rgba = "rgb";
      defaultFonts = {
        sansSerif = [ "IBM Plex Sans" "Inter" "Noto Sans" ];
        monospace = [ "IBM Plex Mono" "JetBrainsMono Nerd Font" "Noto Sans Mono" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
      "inode/directory" = [ "thunar.desktop" ];
      "text/plain" = [ "code.desktop" ];
      "application/pdf" = [ "firefox.desktop" ];
      "image/png" = [ "firefox.desktop" ];
      "image/jpeg" = [ "firefox.desktop" ];
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "*";
  };
}
