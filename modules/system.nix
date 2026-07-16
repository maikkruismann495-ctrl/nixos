# Base operating system, networking, memory, audio, and hardware-adjacent policy.
{ config, pkgs, lib, primaryUser, ... }:

{
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 8;
    consoleMode = "max";
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 3;

  # Keep the recent kernel required by sched_ext, but avoid unsafe global
  # performance flags. GameMode applies the aggressive profile only to games.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "amdgpu" "tcp_bbr" ];
  boot.tmp.cleanOnBoot = true;

  boot.kernel.sysctl = {
    # zram is fast enough to be preferred before disk-backed swap.
    "vm.swappiness" = 100;
    "vm.page-cluster" = 0;
    "vm.vfs_cache_pressure" = 50;

    # Sensible limits for editors, language servers, and large repositories.
    "fs.inotify.max_user_instances" = 1024;
    "fs.inotify.max_user_watches" = 524288;

    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  # Preserve the existing sched_ext workflow. If this service cannot start,
  # Linux automatically continues with its normal in-kernel scheduler.
  services.scx = {
    enable = true;
    scheduler = "scx_bpfland";
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
    priority = 100;
  };

  services.fstrim.enable = true;
  services.irqbalance.enable = true;
  services.journald.extraConfig = ''
    SystemMaxUse=500M
    MaxRetentionSec=1month
  '';

  # These units otherwise delay boot without helping a normal desktop session.
  systemd.services.NetworkManager-wait-online.enable = false;
  systemd.services.systemd-udev-settle.enable = false;

  nix = {
    settings = {
      experimental-features = [ "nix-command" ];
      auto-optimise-store = true;
      max-jobs = "auto";
      cores = 0;
    };
    daemonIOSchedClass = "idle";
    daemonCPUSchedPolicy = "idle";
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  programs.command-not-found.enable = false;
  documentation.nixos.enable = false;
  services.dbus.implementation = "broker";

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault true;

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
    firewall.enable = true;
  };

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true;
    pam.loginLimits = [
      { domain = "@wheel"; item = "rtprio"; type = "-"; value = 95; }
      { domain = "@wheel"; item = "memlock"; type = "-"; value = "unlimited"; }
      { domain = "@audio"; item = "rtprio"; type = "-"; value = 95; }
      { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
    ];
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };
  services.pulseaudio.enable = false;

  # Bluetooth is available on demand but does not power the adapter at boot.
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
    settings.General = {
      Experimental = true;
      FastConnectable = true;
    };
  };

  # File-manager integration without a full desktop environment.
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;
  services.flatpak.enable = true;

  users.users.${primaryUser} = {
    isNormalUser = true;
    description = primaryUser;
    shell = pkgs.zsh;
    extraGroups = [
      "audio"
      "gamemode"
      "networkmanager"
      "video"
      "wheel"
    ];
  };

  environment.sessionVariables = {
    AMD_VULKAN_ICD = "RADV";
    WINEESYNC = "1";
    WINEFSYNC = "1";
    XCURSOR_SIZE = "24";
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
