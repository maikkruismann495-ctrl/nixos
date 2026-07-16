# Applications, development tools, gaming, shell, tmux, and Neovim.
{ pkgs, tvaColors, ... }:

{
  nixpkgs.config.allowUnfree = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      libva-vdpau-driver
      libvdpau-va-gl
    ];
  };

  programs.steam.enable = true;

  # The aggressive governor and AMD GPU profile are active only while a game
  # uses gamemoderun, instead of wasting power for the entire desktop session.
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
        softrealtime = "auto";
        inhibit_screensaver = 1;
        desiredgov = "performance";
      };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
        amd_performance_level = "high";
      };
    };
  };

  programs.firefox = {
    enable = true;
    policies = {
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DisableTelemetry = true;
      DontCheckDefaultBrowser = true;
      HardwareAcceleration = true;
      NoDefaultBookmarks = true;
      OfferToSaveLogins = true;
      Preferences = {
        "browser.newtabpage.activity-stream.showSponsored" = {
          Value = false;
          Status = "locked";
        };
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = {
          Value = false;
          Status = "locked";
        };
        "browser.tabs.warnOnClose" = {
          Value = true;
          Status = "default";
        };
        "gfx.webrender.all" = {
          Value = true;
          Status = "default";
        };
      };
    };
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  # Project-local toolchains activate automatically after explicit trust.
  # nix-direnv caches the evaluated shell, so returning to a project is fast.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    shellInit = ''
      eval "$(${pkgs.starship}/bin/starship init zsh)"
    '';
  };

  programs.tmux = {
    enable = true;
    shortcut = "Space";
    baseIndex = 1;
    terminal = "tmux-256color";
    plugins = with pkgs.tmuxPlugins; [
      resurrect
      continuum
    ];
    extraConfig = ''
      set -g mouse on
      set -g renumber-windows on
      set -ga terminal-overrides ",xterm-256color:Tc"

      bind q source-file /etc/tmux.conf \; display "CONFIG RELOADED"
      bind v split-window -h -c "#{pane_current_path}"
      bind h split-window -v -c "#{pane_current_path}"

      bind -n M-Left select-pane -L
      bind -n M-Right select-pane -R
      bind -n M-Up select-pane -U
      bind -n M-Down select-pane -D

      bind -n M-1 select-window -t 1
      bind -n M-2 select-window -t 2
      bind -n M-3 select-window -t 3
      bind -n M-4 select-window -t 4
      bind -n M-5 select-window -t 5
      bind -n M-6 select-window -t 6
      bind -n M-7 select-window -t 7
      bind -n M-8 select-window -t 8
      bind -n M-9 select-window -t 9

      set -g status-position bottom
      set -g status-bg "${tvaColors.background}"
      set -g status-fg "${tvaColors.foreground}"
      set -g status-left "#[fg=${tvaColors.amber},bold] #S "
      set -g status-right "#[fg=${tvaColors.muted}] %Y-%m-%d  %H:%M "
      set -g window-status-current-format "#[fg=${tvaColors.background},bg=${tvaColors.amber},bold] #I:#W "
      set -g window-status-format "#[fg=${tvaColors.muted},bg=${tvaColors.surface}] #I:#W "
      set -g pane-active-border-style "fg=${tvaColors.amber}"
      set -g pane-border-style "fg=${tvaColors.bronze}"

      set -g @continuum-restore 'on'
      set -g @continuum-save-interval '15'
    '';
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    configure = {
      packages.tva.start = with pkgs.vimPlugins; [
        nvim-treesitter.withAllGrammars
        telescope-nvim
        plenary-nvim
        nvim-lspconfig
        nvim-cmp
        cmp-nvim-lsp
        cmp-buffer
        cmp-path
        luasnip
        cmp_luasnip
        lualine-nvim
        nvim-tree-lua
        nvim-web-devicons
        nvim-autopairs
      ];
      customRC = ''
        lua << EOF
        vim.opt.number = true
        vim.opt.relativenumber = true
        vim.opt.shiftwidth = 4
        vim.opt.tabstop = 4
        vim.opt.expandtab = true
        vim.opt.smartindent = true
        vim.opt.termguicolors = true
        vim.opt.wrap = false
        vim.opt.signcolumn = "yes"
        vim.opt.updatetime = 250
        vim.g.mapleader = " "

        local palette = {
          bg = "${tvaColors.background}",
          surface = "${tvaColors.surface}",
          fg = "${tvaColors.foreground}",
          muted = "${tvaColors.muted}",
          amber = "${tvaColors.amber}",
          orange = "${tvaColors.orange}",
          olive = "${tvaColors.olive}",
          urgent = "${tvaColors.urgent}",
        }

        vim.cmd("highlight clear")
        vim.g.colors_name = "tva-crt"
        local hl = vim.api.nvim_set_hl
        hl(0, "Normal", { fg = palette.fg, bg = palette.bg })
        hl(0, "NormalFloat", { fg = palette.fg, bg = palette.surface })
        hl(0, "Comment", { fg = palette.muted, italic = true })
        hl(0, "Cursor", { fg = palette.bg, bg = palette.amber })
        hl(0, "CursorLine", { bg = palette.surface })
        hl(0, "Visual", { fg = palette.bg, bg = palette.amber })
        hl(0, "Search", { fg = palette.bg, bg = palette.orange, bold = true })
        hl(0, "String", { fg = palette.olive })
        hl(0, "Number", { fg = palette.amber })
        hl(0, "Function", { fg = palette.amber })
        hl(0, "Keyword", { fg = palette.orange, bold = true })
        hl(0, "Type", { fg = palette.olive })
        hl(0, "Identifier", { fg = palette.fg })
        hl(0, "Error", { fg = palette.urgent, bold = true })
        hl(0, "DiagnosticError", { fg = palette.urgent })
        hl(0, "DiagnosticWarn", { fg = palette.orange })
        hl(0, "DiagnosticInfo", { fg = palette.olive })

        require("nvim-autopairs").setup({})
        require("nvim-tree").setup({ view = { width = 34 } })
        require("nvim-treesitter.configs").setup({
          highlight = { enable = true },
          indent = { enable = true },
        })

        local telescope = require("telescope.builtin")
        vim.keymap.set("n", "<leader>ff", telescope.find_files)
        vim.keymap.set("n", "<leader>fg", telescope.live_grep)
        vim.keymap.set("n", "<leader>fb", telescope.buffers)
        vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>")

        local cmp = require("cmp")
        cmp.setup({
          snippet = {
            expand = function(args) require("luasnip").lsp_expand(args.body) end,
          },
          mapping = cmp.mapping.preset.insert({
            ["<C-b>"] = cmp.mapping.scroll_docs(-4),
            ["<C-f>"] = cmp.mapping.scroll_docs(4),
            ["<C-Space>"] = cmp.mapping.complete(),
            ["<CR>"] = cmp.mapping.confirm({ select = true }),
          }),
          sources = cmp.config.sources({
            { name = "nvim_lsp" },
            { name = "luasnip" },
            { name = "path" },
            { name = "buffer" },
          }),
        })

        local capabilities = require("cmp_nvim_lsp").default_capabilities()
        local servers = { "nixd", "lua_ls", "pyright", "rust_analyzer", "clangd", "ts_ls" }
        for _, server in ipairs(servers) do
          vim.lsp.config(server, { capabilities = capabilities })
          vim.lsp.enable(server)
        end

        require("lualine").setup({
          options = {
            theme = {
              normal = {
                a = { fg = palette.bg, bg = palette.amber, gui = "bold" },
                b = { fg = palette.fg, bg = palette.surface },
                c = { fg = palette.muted, bg = palette.bg },
              },
              insert = { a = { fg = palette.bg, bg = palette.olive, gui = "bold" } },
              visual = { a = { fg = palette.bg, bg = palette.orange, gui = "bold" } },
              replace = { a = { fg = palette.bg, bg = palette.urgent, gui = "bold" } },
              inactive = { a = { fg = palette.muted, bg = palette.surface } },
            },
            section_separators = "",
            component_separators = "|",
          },
        })
        EOF
      '';
    };
  };

  environment.shellAliases = {
    dev = "tva-dev";
    maxbuild = "tva-build";
    rebuild = "nixos-rebuild-safe";
    health = "nixos-health";
    ll = "eza -lah --group-directories-first";
    cat = "bat";
    grep = "rg";
  };

  environment.etc."xdg/applications/tva-dev.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=TVA Dev Environment
    GenericName=Project Environment
    Comment=Detect a project and prepare its Nix development toolchain
    Exec=tva-dev
    Icon=utilities-terminal
    Terminal=false
    Categories=Development;Utility;
    Keywords=development;nix;project;toolchain;
    StartupNotify=true
  '';

  environment.systemPackages = with pkgs; [
    # Development and shells
    bat
    bun
    cargo
    clang
    clang-tools
    cmake
    curl
    dotnet-sdk
    delta
    eza
    fd
    gcc
    gh
    git
    jq
    fzf
    lazydocker
    lazygit
    lua-language-server
    nixd
    nixfmt-rfc-style
    ninja
    nodejs
    pyright
    python3
    python3Packages.pip
    ripgrep
    rust-analyzer
    rustc
    shellcheck
    starship
    tree
    typescript-language-server
    unzip
    vscode
    wget
    xdg-utils
    yq
    zip

    # CLI and system diagnostics
    btop
    chafa
    fastfetch
    file
    htop
    killall
    libnotify
    libqalculate
    libva-utils
    lsof
    mesa-demos
    ncdu
    pciutils
    radeontop
    scrot
    strace
    trash-cli
    usbutils
    vulkan-tools
    xclip
    xsel
    yazi

    # Gaming - existing applications preserved
    corectrl
    dxvk
    gamescope
    lutris
    mangohud
    noriskclient-launcher
    protonup-qt
    vinegar
    vkbasalt
    wineWowPackages.stable
    winetricks

    # Desktop applications and i3 support
    adwaita-qt
    brightnessctl
    clipmenu
    discord
    dunst
    feh
    flameshot
    gnome-themes-extra
    i3
    i3lock-color
    imagemagick
    kitty
    ncspot
    networkmanager
    papirus-icon-theme
    pavucontrol
    picom
    playerctl
    polkit_gnome
    polybar
    qutebrowser
    rofi
    rofi-calc
    rofi-emoji
    spotify
    vesktop
    xarchiver
    xdotool
    xrandr
    xsetroot
  ];
}
