# Central CRT-industrial palette and generated application configuration.
{ pkgs, ... }:

let
  colors = {
    background = "#0e0a08";
    panel = "#ee18110d";
    surface = "#18110d";
    surfaceAlt = "#251a14";
    foreground = "#d2bea0";
    muted = "#9f825e";
    amber = "#d7a15d";
    orange = "#c8792c";
    rust = "#82401f";
    olive = "#66654a";
    mauve = "#70585d";
    bronze = "#594339";
    urgent = "#a84d3a";
  };

  wallpaper = ../assets/tva-crt-blockfield-wallpaper.png;
in
{
  # Other modules receive this small palette as an ordinary module argument.
  _module.args.tvaColors = colors;

  environment.sessionVariables = {
    TVA_WALLPAPER = "${wallpaper}";
    NIXOS_CONFIG_DIR = "/etc/nixos";
  };

  environment.etc."xdg/i3/config".text = ''
    # Minimal CRT workstation - i3
    set $mod Mod4
    set $term ${pkgs.kitty}/bin/kitty --class=tva_terminal -e ${pkgs.tmux}/bin/tmux new -A -s main
    set $menu ${pkgs.rofi}/bin/rofi -show drun
    set $browser ${pkgs.firefox}/bin/firefox
    set $files ${pkgs.kitty}/bin/kitty --class=tva_yazi -e ${pkgs.yazi}/bin/yazi

    font pango:IBM Plex Mono 10
    floating_modifier $mod
    focus_follows_mouse no
    focus_on_window_activation smart
    mouse_warping output
    workspace_auto_back_and_forth yes

    default_border pixel 1
    default_floating_border pixel 1
    smart_borders on
    smart_gaps on
    gaps inner 10
    gaps outer 14
    title_align center

    set $bg ${colors.background}
    set $surface ${colors.surface}
    set $fg ${colors.foreground}
    set $muted ${colors.muted}
    set $amber ${colors.amber}
    set $orange ${colors.orange}
    set $bronze ${colors.bronze}
    set $urgent ${colors.urgent}

    # class                 border   background text     indicator child_border
    client.focused          $amber   $surface   $fg      $orange   $amber
    client.focused_inactive $bronze  $surface   $muted   $bronze   $bronze
    client.unfocused        $bg      $bg        $muted   $bg       $bg
    client.urgent           $urgent  $urgent    $fg      $urgent   $urgent
    client.placeholder      $surface $surface   $muted   $surface  $surface

    # Dialogs and utility windows float predictably.
    for_window [class="(?i)pavucontrol"] floating enable, resize set 900 620, move position center
    for_window [class="(?i)flameshot"] floating enable
    for_window [title="(?i)picture-in-picture"] floating enable, sticky enable
    for_window [window_role="pop-up"] floating enable, move position center
    for_window [window_type="dialog"] floating enable, move position center
    for_window [class="^tva_scratch_"] floating enable, border pixel 1, move position center
    for_window [class="tva_scratch_term"] resize set 1100 680
    for_window [class="tva_scratch_python"] resize set 900 620
    for_window [class="tva_scratch_btop"] resize set 1100 680
    for_window [class="tva_scratch_git"] resize set 1100 680
    for_window [class="tva_scratch_nvim"] resize set 1100 680
    for_window [class="tva_scratch_music"] resize set 1000 650
    for_window [class="tva_network"] floating enable, resize set 900 620, move position center
    for_window [class="tva_config"] floating enable, resize set 1200 760, move position center
    for_window [class="tva_dev"] floating enable, border pixel 1, resize set 1100 720, move position center

    # Applications
    bindsym $mod+Return exec $term
    bindsym $mod+space exec --no-startup-id $menu
    bindsym $mod+q kill
    bindsym Mod1+F4 kill
    bindsym $mod+w exec $browser
    bindsym $mod+e exec $files
    bindsym $mod+Shift+e exec ${pkgs.thunar}/bin/thunar
    bindsym $mod+f fullscreen toggle
    bindsym $mod+t layout toggle tabbed split

    # Focus: Vim keys and familiar cursor keys.
    bindsym $mod+h focus left
    bindsym $mod+j focus down
    bindsym $mod+k focus up
    bindsym $mod+l focus right
    bindsym $mod+Left focus left
    bindsym $mod+Down focus down
    bindsym $mod+Up focus up
    bindsym $mod+Right focus right

    # Move windows.
    bindsym $mod+Shift+h move left
    bindsym $mod+Shift+j move down
    bindsym $mod+Shift+k move up
    bindsym $mod+Shift+l move right
    bindsym $mod+Shift+Left move left
    bindsym $mod+Shift+Down move down
    bindsym $mod+Shift+Up move up
    bindsym $mod+Shift+Right move right

    # Numbered workspaces stay immediately understandable.
    set $ws1 "01 DEV"
    set $ws2 "02 WEB"
    set $ws3 "03 TERM"
    set $ws4 "04 GAME"
    set $ws5 "05 CHAT"
    set $ws6 "06 DOC"
    set $ws7 "07 GIT"
    set $ws8 "08 VM"
    set $ws9 "09 MON"
    set $ws10 "10 MISC"

    workspace $ws1 output DisplayPort-0
    workspace $ws2 output DisplayPort-0
    workspace $ws3 output DisplayPort-0
    workspace $ws4 output DisplayPort-0
    workspace $ws5 output DisplayPort-0
    workspace $ws6 output DisplayPort-0
    workspace $ws7 output DisplayPort-0
    workspace $ws8 output DisplayPort-0
    workspace $ws9 output DisplayPort-0
    workspace $ws10 output HDMI-A-0

    assign [class="(?i)firefox"] $ws2
    assign [class="(?i)qutebrowser"] $ws2
    assign [class="(?i)steam"] $ws4
    assign [class="(?i)discord"] $ws5
    assign [class="(?i)vesktop"] $ws5

    bindsym $mod+1 workspace number $ws1
    bindsym $mod+2 workspace number $ws2
    bindsym $mod+3 workspace number $ws3
    bindsym $mod+4 workspace number $ws4
    bindsym $mod+5 workspace number $ws5
    bindsym $mod+6 workspace number $ws6
    bindsym $mod+7 workspace number $ws7
    bindsym $mod+8 workspace number $ws8
    bindsym $mod+9 workspace number $ws9
    bindsym $mod+0 workspace number $ws10

    bindsym $mod+Shift+1 move container to workspace number $ws1
    bindsym $mod+Shift+2 move container to workspace number $ws2
    bindsym $mod+Shift+3 move container to workspace number $ws3
    bindsym $mod+Shift+4 move container to workspace number $ws4
    bindsym $mod+Shift+5 move container to workspace number $ws5
    bindsym $mod+Shift+6 move container to workspace number $ws6
    bindsym $mod+Shift+7 move container to workspace number $ws7
    bindsym $mod+Shift+8 move container to workspace number $ws8
    bindsym $mod+Shift+9 move container to workspace number $ws9
    bindsym $mod+Shift+0 move container to workspace number $ws10

    bindsym $mod+Tab workspace back_and_forth
    bindsym $mod+comma focus output left
    bindsym $mod+period move workspace to output right

    # Scratchpads and workstation tools.
    bindsym $mod+a exec --no-startup-id tva-scratchpad term
    bindsym $mod+s exec --no-startup-id tva-scratchpad python
    bindsym $mod+d exec --no-startup-id tva-scratchpad btop
    bindsym $mod+g exec --no-startup-id tva-scratchpad git
    bindsym $mod+n exec --no-startup-id tva-scratchpad nvim
    bindsym $mod+m exec --no-startup-id tva-scratchpad music
    bindsym $mod+v exec --no-startup-id tva-clipboard
    bindsym $mod+c exec --no-startup-id ${pkgs.rofi}/bin/rofi -show calc -modi calc
    bindsym $mod+x exec --no-startup-id tva-lock
    bindsym $mod+F1 exec --no-startup-id tva-keys
    bindsym $mod+Shift+n exec --no-startup-id tva-network
    bindsym $mod+Shift+b exec --no-startup-id tva-bluetooth
    bindsym $mod+Shift+d exec --no-startup-id tva-dev
    bindsym $mod+Ctrl+e exec --no-startup-id nixos-config
    bindsym $mod+Ctrl+r exec --no-startup-id ${pkgs.kitty}/bin/kitty --class=tva_rebuild --title='NIXOS REBUILD' -e nixos-rebuild-safe
    bindsym $mod+Shift+F1 exec --no-startup-id ${pkgs.kitty}/bin/kitty --class=tva_health --title='SYSTEM HEALTH' -e nixos-health

    # Resize mode.
    bindsym $mod+r mode "resize"
    mode "resize" {
      bindsym h resize shrink width 10 px or 10 ppt
      bindsym j resize grow height 10 px or 10 ppt
      bindsym k resize shrink height 10 px or 10 ppt
      bindsym l resize grow width 10 px or 10 ppt
      bindsym Left resize shrink width 10 px or 10 ppt
      bindsym Down resize grow height 10 px or 10 ppt
      bindsym Up resize shrink height 10 px or 10 ppt
      bindsym Right resize grow width 10 px or 10 ppt
      bindsym Return mode "default"
      bindsym Escape mode "default"
    }

    # Media, screenshots, and session control.
    bindsym XF86AudioRaiseVolume exec --no-startup-id tva-volume up
    bindsym XF86AudioLowerVolume exec --no-startup-id tva-volume down
    bindsym XF86AudioMute exec --no-startup-id tva-volume mute
    bindsym XF86MonBrightnessUp exec --no-startup-id tva-brightness up
    bindsym XF86MonBrightnessDown exec --no-startup-id tva-brightness down
    bindsym XF86AudioPlay exec --no-startup-id ${pkgs.playerctl}/bin/playerctl play-pause
    bindsym XF86AudioNext exec --no-startup-id ${pkgs.playerctl}/bin/playerctl next
    bindsym XF86AudioPrev exec --no-startup-id ${pkgs.playerctl}/bin/playerctl previous
    bindsym Print exec --no-startup-id tva-shot full
    bindsym $mod+Shift+s exec --no-startup-id tva-shot region
    bindsym $mod+Escape exec --no-startup-id tva-power
    bindsym $mod+Shift+p exec --no-startup-id tva-power

    # Only lightweight, useful session processes are started.
    exec --no-startup-id ${pkgs.dunst}/bin/dunst -config /etc/xdg/dunst/dunstrc
    exec --no-startup-id tva-wallpaper
    exec --no-startup-id tva-display
    exec --no-startup-id ${pkgs.picom}/bin/picom --config /etc/xdg/picom.conf
    exec --no-startup-id /run/current-system/sw/libexec/polkit-gnome-authentication-agent-1
    exec --no-startup-id ${pkgs.clipmenu}/bin/clipmenud
    exec --no-startup-id ${pkgs.autotiling}/bin/autotiling
    exec_always --no-startup-id tva-idle-off
    exec_always --no-startup-id tva-polybar

    bindsym $mod+Shift+c reload
    bindsym $mod+Shift+r restart
  '';

  environment.etc."xdg/polybar/config.ini".text = ''
    [colors]
    background = ${colors.background}
    surface = ${colors.surface}
    surface-alt = ${colors.surfaceAlt}
    foreground = ${colors.foreground}
    muted = ${colors.muted}
    amber = ${colors.amber}
    orange = ${colors.orange}
    olive = ${colors.olive}
    bronze = ${colors.bronze}
    urgent = ${colors.urgent}
    panel = #ee18110d
    transparent = #00000000

    [bar/base]
    monitor = ''${env:MONITOR:}
    width = 100%
    height = 26
    offset-x = 0
    offset-y = 14
    fixed-center = true
    background = ${colors.panel}
    foreground = ${colors.foreground}
    line-size = 1
    border-size = 1
    border-color = ${colors.amber}
    radius = 0
    padding-left = 1
    padding-right = 1
    module-margin = 0
    separator =
    font-0 = IBM Plex Mono:style=Medium:size=9;2
    font-1 = JetBrainsMono Nerd Font:style=Regular:size=9;2
    cursor-click = pointer
    cursor-scroll = ns-resize
    enable-ipc = true
    wm-restack = i3
    override-redirect = false

    [bar/tva-left]
    inherit = bar/base
    width = 25%
    offset-x = 1%
    modules-left = xworkspaces

    [bar/tva-center]
    inherit = bar/base
    width = 16%
    offset-x = 42%
    modules-center = date

    [bar/tva-right]
    inherit = bar/base
    width = 36%
    offset-x = 63%
    modules-right = cpu memory network pulseaudio bluetooth tray power

    [module/launcher]
    type = custom/text
    content = " APPS "
    content-background = ${colors.surface}
    content-foreground = ${colors.amber}
    click-left = rofi -show drun

    [module/xworkspaces]
    type = internal/xworkspaces
    pin-workspaces = false
    enable-click = true
    enable-scroll = true
    label-active = %index%
    label-active-background = ${colors.amber}
    label-active-foreground = ${colors.background}
    label-active-padding = 1
    label-occupied = %index%
    label-occupied-background = ${colors.surface}
    label-occupied-foreground = ${colors.foreground}
    label-occupied-padding = 1
    label-urgent = %index%
    label-urgent-background = ${colors.urgent}
    label-urgent-foreground = ${colors.foreground}
    label-urgent-padding = 1
    label-empty = %index%
    label-empty-background = ${colors.surface}
    label-empty-foreground = ${colors.bronze}
    label-empty-padding = 1

    [module/xwindow]
    type = internal/xwindow
    label = " %title:0:28:...% "
    label-empty = " desktop "
    label-background = ${colors.surface}
    label-foreground = ${colors.foreground}

    [module/date]
    type = internal/date
    interval = 5
    date = %Y-%m-%d
    time = %H:%M
    label = "%date%  %time%"
    label-background = ${colors.panel}
    label-foreground = ${colors.amber}

    [module/cpu]
    type = internal/cpu
    interval = 3
    format = <label>
    format-prefix = " CPU "
    format-background = ${colors.panel}
    format-foreground = ${colors.foreground}
    label = %percentage:2%%
    click-left = kitty -e btop

    [module/memory]
    type = internal/memory
    interval = 5
    format = <label>
    format-prefix = " MEM "
    format-background = ${colors.panel}
    format-foreground = ${colors.foreground}
    label = %percentage_used:2%%
    click-left = kitty -e btop

    [module/filesystem]
    type = internal/fs
    interval = 30
    mount-0 = /
    format-mounted = <label-mounted>
    format-mounted-background = ${colors.surface}
    format-mounted-foreground = ${colors.foreground}
    label-mounted = "  DISK %percentage_used%%"
    label-unmounted = "  DISK N/A"

    [module/network]
    type = custom/script
    interval = 10
    exec = ${pkgs.networkmanager}/bin/nmcli -t -f STATE general
    format = <label>
    format-prefix = " NET "
    format-background = ${colors.panel}
    format-foreground = ${colors.olive}
    label = %output%
    click-left = tva-network

    [module/pulseaudio]
    type = internal/pulseaudio
    use-ui-max = true
    interval = 2
    format-volume = <label-volume>
    format-volume-background = ${colors.panel}
    format-volume-foreground = ${colors.foreground}
    label-volume = " VOL %percentage%%"
    label-muted = " VOL --"
    label-muted-background = ${colors.panel}
    label-muted-foreground = ${colors.urgent}
    click-left = ${pkgs.pavucontrol}/bin/pavucontrol
    click-right = tva-volume mute
    scroll-up = tva-volume up
    scroll-down = tva-volume down

    [module/bluetooth]
    type = custom/script
    interval = 10
    exec = tva-bluetooth status
    format = <label>
    format-background = ${colors.panel}
    format-foreground = ${colors.muted}
    label = " %output%"
    click-left = tva-bluetooth

    [module/battery]
    type = internal/battery
    full-at = 98
    low-at = 15
    battery = BAT0
    adapter = AC
    poll-interval = 10
    format-charging = <label-charging>
    format-discharging = <label-discharging>
    format-full = <label-full>
    format-charging-background = ${colors.surface}
    format-discharging-background = ${colors.surface}
    format-full-background = ${colors.surface}
    label-charging = "  BAT +%percentage%%"
    label-discharging = "  BAT %percentage%%"
    label-full = "  BAT FULL"

    [module/tray]
    type = internal/tray
    format-background = ${colors.panel}
    tray-background = ${colors.panel}
    tray-spacing = 3px
    tray-size = 14

    [module/power]
    type = custom/text
    content = " PWR "
    content-background = ${colors.panel}
    content-foreground = ${colors.orange}
    click-left = tva-power
  '';

  environment.etc."xdg/rofi/config.rasi".text = ''
    configuration {
      modi: "drun,run,window";
      show-icons: false;
      icon-theme: "Papirus-Dark";
      font: "IBM Plex Mono Medium 10";
      terminal: "kitty";
      display-drun: "APPS";
      display-run: "RUN";
      display-window: "WINDOW";
      drun-display-format: "{name}";
      disable-history: false;
      matching: "fuzzy";
      sort: true;
    }

    @theme "/dev/null"

    * {
      background: ${colors.background};
      surface: ${colors.surface};
      selected: ${colors.surfaceAlt};
      foreground: ${colors.foreground};
      muted: ${colors.muted};
      amber: ${colors.amber};
      orange: ${colors.orange};
    }

    window {
      width: 34%;
      background-color: @background;
      border: 1px;
      border-color: @amber;
      border-radius: 0px;
      padding: 8px;
    }

    mainbox {
      background-color: transparent;
      spacing: 8px;
    }

    inputbar {
      children: [ prompt, entry ];
      background-color: @surface;
      text-color: @foreground;
      padding: 9px 10px;
      spacing: 10px;
    }

    prompt {
      background-color: transparent;
      text-color: @amber;
      font: "IBM Plex Mono Bold 10";
    }

    entry {
      background-color: transparent;
      text-color: @foreground;
      placeholder: "type to search";
      placeholder-color: @muted;
    }

    listview {
      columns: 1;
      lines: 8;
      spacing: 1px;
      cycle: true;
      dynamic: true;
      scrollbar: false;
      background-color: @surface;
      padding: 4px;
    }

    element {
      padding: 8px 9px;
      background-color: transparent;
      text-color: @muted;
    }

    element selected {
      background-color: @amber;
      text-color: @background;
      border: 0px;
    }

    element-icon {
      size: 18px;
      margin: 0px 8px 0px 0px;
      background-color: transparent;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
      vertical-align: 0.5;
    }
  '';

  environment.etc."xdg/picom.conf".text = ''
    backend = "glx";
    vsync = true;
    use-damage = true;
    corner-radius = 0;
    shadow = false;

    # Short stock-Picom fades add motion without an animation fork.
    fading = true;
    fade-delta = 4;
    fade-in-step = 0.08;
    fade-out-step = 0.08;
    no-fading-openclose = false;
    active-opacity = 1.0;
    inactive-opacity = 1.0;
    frame-opacity = 1.0;
    inactive-dim = 0.0;

    # No blur or shadows; fullscreen clients can bypass composition entirely.
    blur-background = false;
    unredir-if-possible = true;
    detect-client-opacity = true;
    detect-rounded-corners = false;
  '';

  environment.etc."xdg/dunst/dunstrc".text = ''
    [global]
    monitor = 0
    follow = mouse
    width = 320
    height = 110
    origin = top-right
    offset = 18x52
    notification_limit = 4
    progress_bar = true
    progress_bar_height = 4
    progress_bar_frame_width = 1
    progress_bar_min_width = 150
    progress_bar_max_width = 320
    indicate_hidden = yes
    separator_height = 2
    padding = 10
    horizontal_padding = 11
    text_icon_padding = 8
    frame_width = 1
    frame_color = "${colors.amber}"
    separator_color = frame
    sort = yes
    font = IBM Plex Mono 9
    line_height = 2
    markup = full
    format = "<b>%s</b>\n%b"
    alignment = left
    vertical_alignment = center
    word_wrap = yes
    ellipsize = middle
    icon_position = left
    max_icon_size = 24
    history_length = 30
    corner_radius = 0
    mouse_left_click = do_action, close_current
    mouse_middle_click = close_current
    mouse_right_click = close_all

    [urgency_low]
    background = "${colors.surface}f2"
    foreground = "${colors.muted}"
    timeout = 5

    [urgency_normal]
    background = "${colors.surface}f7"
    foreground = "${colors.foreground}"
    timeout = 8

    [urgency_critical]
    background = "${colors.surface}ff"
    foreground = "${colors.foreground}"
    frame_color = "${colors.urgent}"
    timeout = 0
  '';

  environment.etc."xdg/kitty/kitty.conf".text = ''
    font_family IBM Plex Mono
    bold_font auto
    italic_font auto
    bold_italic_font auto
    font_size 11.0
    disable_ligatures cursor

    window_padding_width 8
    confirm_os_window_close 0
    remember_window_size no
    initial_window_width 1100
    initial_window_height 700
    background_opacity 0.96
    dynamic_background_opacity no

    cursor_shape block
    cursor_blink_interval 0.6
    cursor_stop_blinking_after 10
    scrollback_lines 5000
    enable_audio_bell no
    sync_to_monitor yes

    foreground ${colors.foreground}
    background ${colors.background}
    selection_foreground ${colors.background}
    selection_background ${colors.amber}
    cursor ${colors.amber}
    cursor_text_color ${colors.background}
    url_color ${colors.orange}
    active_border_color ${colors.amber}
    inactive_border_color ${colors.bronze}

    tab_bar_edge top
    tab_bar_style separator
    tab_separator " | "
    active_tab_foreground ${colors.background}
    active_tab_background ${colors.amber}
    inactive_tab_foreground ${colors.muted}
    inactive_tab_background ${colors.surface}

    color0 ${colors.surfaceAlt}
    color8 ${colors.bronze}
    color1 ${colors.urgent}
    color9 #bd6752
    color2 ${colors.olive}
    color10 #878866
    color3 ${colors.amber}
    color11 ${colors.amber}
    color4 ${colors.bronze}
    color12 #8f7662
    color5 ${colors.mauve}
    color13 #92737a
    color6 #5c7169
    color14 #7f968d
    color7 ${colors.foreground}
    color15 #eadbc4
  '';

  environment.etc."xdg/gtk-3.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-application-prefer-dark-theme=1
    gtk-icon-theme-name=Papirus-Dark
    gtk-cursor-theme-name=Adwaita
    gtk-cursor-theme-size=24
    gtk-font-name=IBM Plex Sans 10
    gtk-enable-animations=1
    gtk-decoration-layout=menu:minimize,maximize,close
  '';

  environment.etc."xdg/gtk-4.0/settings.ini".text = ''
    [Settings]
    gtk-theme-name=Adwaita-dark
    gtk-application-prefer-dark-theme=1
    gtk-icon-theme-name=Papirus-Dark
    gtk-cursor-theme-name=Adwaita
    gtk-cursor-theme-size=24
    gtk-font-name=IBM Plex Sans 10
    gtk-enable-animations=1
  '';

  environment.etc."xdg/gtk-3.0/gtk.css".text = ''
    @define-color accent_color ${colors.amber};
    @define-color accent_bg_color ${colors.orange};
    @define-color accent_fg_color ${colors.background};
    @define-color window_bg_color ${colors.surface};
    @define-color window_fg_color ${colors.foreground};
    @define-color view_bg_color ${colors.background};
    @define-color view_fg_color ${colors.foreground};

    window,
    button,
    entry,
    menu,
    popover,
    tooltip {
      border-radius: 0;
    }

    selection,
    treeview.view:selected,
    row:selected {
      background-color: ${colors.orange};
      color: ${colors.background};
    }
  '';

  environment.etc."xdg/gtk-4.0/gtk.css".text = ''
    @define-color accent_color ${colors.amber};
    @define-color accent_bg_color ${colors.orange};
    @define-color accent_fg_color ${colors.background};
    @define-color window_bg_color ${colors.surface};
    @define-color window_fg_color ${colors.foreground};
    @define-color view_bg_color ${colors.background};
    @define-color view_fg_color ${colors.foreground};

    window,
    button,
    entry,
    menu,
    popover,
    tooltip {
      border-radius: 0;
    }
  '';

  environment.etc."xdg/fastfetch/config.jsonc".text = ''
    {
      "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
      "logo": { "type": "none" },
      "display": {
        "separator": ": ",
        "color": { "keys": "yellow", "title": "yellow" }
      },
      "modules": [
        "title", "separator", "os", "kernel", "uptime", "packages",
        "wm", "terminal", "cpu", "gpu", "memory", "disk", "localip"
      ]
    }
  '';

  environment.etc."starship.toml".text = ''
    add_newline = false
    format = "$username$hostname$directory$git_branch$git_status$nix_shell$cmd_duration$line_break$character"
    palette = "crt"

    [palettes.crt]
    background = "${colors.background}"
    surface = "${colors.surface}"
    foreground = "${colors.foreground}"
    muted = "${colors.muted}"
    amber = "${colors.amber}"
    orange = "${colors.orange}"
    olive = "${colors.olive}"
    urgent = "${colors.urgent}"

    [username]
    show_always = false
    style_user = "bold amber"
    format = "[$user]($style) "

    [hostname]
    ssh_only = true
    style = "muted"
    format = "[@$hostname]($style) "

    [directory]
    style = "bold foreground"
    truncation_length = 4
    format = "[$path]($style) "

    [git_branch]
    symbol = "git:"
    style = "orange"
    format = "[$symbol$branch]($style) "

    [git_status]
    style = "urgent"
    format = "[$all_status$ahead_behind]($style) "

    [nix_shell]
    symbol = "nix:"
    style = "olive"

    [cmd_duration]
    min_time = 1500
    style = "muted"
    format = "[$duration]($style) "

    [character]
    success_symbol = "[>](bold amber)"
    error_symbol = "[>](bold urgent)"
  '';
  environment.sessionVariables.STARSHIP_CONFIG = "/etc/starship.toml";

  environment.etc."xdg/btop/btop.conf".text = ''
    color_theme = "tva"
    theme_background = True
    truecolor = True
    force_tty = False
    rounded_corners = False
    graph_symbol = "braille"
    update_ms = 1000
    proc_sorting = "cpu lazy"
    proc_reversed = False
    proc_tree = False
    show_gpu_info = "Auto"
    show_battery = True
  '';

  environment.etc."xdg/btop/themes/tva.theme".text = ''
    theme[main_bg]="${colors.background}"
    theme[main_fg]="${colors.foreground}"
    theme[title]="${colors.amber}"
    theme[hi_fg]="${colors.orange}"
    theme[selected_bg]="${colors.surfaceAlt}"
    theme[selected_fg]="${colors.foreground}"
    theme[inactive_fg]="${colors.bronze}"
    theme[graph_text]="${colors.muted}"
    theme[meter_bg]="${colors.surfaceAlt}"
    theme[proc_misc]="${colors.olive}"
    theme[cpu_box]="${colors.bronze}"
    theme[mem_box]="${colors.bronze}"
    theme[net_box]="${colors.bronze}"
    theme[proc_box]="${colors.bronze}"
    theme[div_line]="${colors.bronze}"
    theme[temp_start]="${colors.olive}"
    theme[temp_mid]="${colors.amber}"
    theme[temp_end]="${colors.urgent}"
    theme[cpu_start]="${colors.olive}"
    theme[cpu_mid]="${colors.amber}"
    theme[cpu_end]="${colors.orange}"
    theme[free_start]="${colors.olive}"
    theme[free_mid]="${colors.amber}"
    theme[free_end]="${colors.orange}"
    theme[cached_start]="${colors.bronze}"
    theme[cached_mid]="${colors.muted}"
    theme[cached_end]="${colors.foreground}"
    theme[available_start]="${colors.olive}"
    theme[available_mid]="${colors.amber}"
    theme[available_end]="${colors.foreground}"
    theme[used_start]="${colors.amber}"
    theme[used_mid]="${colors.orange}"
    theme[used_end]="${colors.urgent}"
    theme[download_start]="${colors.olive}"
    theme[download_mid]="${colors.amber}"
    theme[download_end]="${colors.foreground}"
    theme[upload_start]="${colors.bronze}"
    theme[upload_mid]="${colors.orange}"
    theme[upload_end]="${colors.urgent}"
  '';

  environment.etc."xdg/lazygit/config.yml".text = ''
    gui:
      nerdFontsVersion: "3"
      border: single
      showRandomTip: false
      theme:
        activeBorderColor: ["${colors.amber}", "bold"]
        inactiveBorderColor: ["${colors.bronze}"]
        searchingActiveBorderColor: ["${colors.orange}", "bold"]
        optionsTextColor: ["${colors.muted}"]
        selectedLineBgColor: ["${colors.surfaceAlt}"]
        cherryPickedCommitBgColor: ["${colors.olive}"]
        cherryPickedCommitFgColor: ["${colors.foreground}"]
    git:
      paging:
        colorArg: always
        pager: delta --dark --paging=never
  '';

  environment.etc."xdg/yazi/theme.toml".text = ''
    [manager]
    cwd = { fg = "${colors.amber}" }
    hovered = { fg = "${colors.background}", bg = "${colors.amber}", bold = true }
    preview_hovered = { underline = true }
    find_keyword = { fg = "${colors.orange}", bold = true }
    find_position = { fg = "${colors.muted}" }
    marker_copied = { fg = "${colors.olive}", bg = "${colors.olive}" }
    marker_cut = { fg = "${colors.urgent}", bg = "${colors.urgent}" }
    marker_marked = { fg = "${colors.amber}", bg = "${colors.amber}" }
    marker_selected = { fg = "${colors.orange}", bg = "${colors.orange}" }

    [status]
    separator_open = ""
    separator_close = ""
    separator_style = { fg = "${colors.bronze}", bg = "${colors.bronze}" }
    mode_normal = { fg = "${colors.background}", bg = "${colors.amber}", bold = true }
    mode_select = { fg = "${colors.background}", bg = "${colors.orange}", bold = true }
    mode_unset = { fg = "${colors.background}", bg = "${colors.urgent}", bold = true }
    progress_label = { fg = "${colors.foreground}", bold = true }
    progress_normal = { fg = "${colors.amber}", bg = "${colors.surfaceAlt}" }
    progress_error = { fg = "${colors.urgent}", bg = "${colors.surfaceAlt}" }

    [input]
    border = { fg = "${colors.amber}" }
    title = { fg = "${colors.foreground}" }
    value = { fg = "${colors.foreground}" }
    selected = { reversed = true }

    [select]
    border = { fg = "${colors.amber}" }
    active = { fg = "${colors.orange}", bold = true }
    inactive = { fg = "${colors.muted}" }
  '';

  environment.etc."xdg/ncspot/config.toml".text = ''
    use_nerdfont = true
    notify = true
    cover_max_scale = 1

    [theme]
    background = "black"
    primary = "light white"
    secondary = "yellow"
    title = "yellow"
    playing = "yellow"
    playing_selected = "black"
    playing_bg = "yellow"
    highlight = "black"
    highlight_bg = "yellow"
    error = "light red"
    error_bg = "black"
    statusbar = "black"
    statusbar_progress = "yellow"
    statusbar_bg = "yellow"
    cmdline = "white"
    cmdline_bg = "black"
  '';

  environment.etc."xdg/flameshot/flameshot.ini".text = ''
    [General]
    contrastOpacity=188
    contrastUiColor=${colors.surfaceAlt}
    drawColor=${colors.orange}
    drawFontSize=10
    saveAsFileExtension=png
    showDesktopNotification=false
    showHelp=false
    showMagnifier=true
    uiColor=${colors.amber}
  '';
}
