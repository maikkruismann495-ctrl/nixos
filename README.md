# Minimal TVA CRT Workstation

This is a non-flake, non-Home-Manager NixOS configuration for an AMD i3 workstation. It keeps the existing applications, workspaces, monitor layout, Steam setup, and user `torbenn`, while using a quieter CRT-industrial visual language: dark negative space, thin amber outlines, muted terminal colors, and restrained block geometry.

The design is inspired by the layout discipline of the referenced TVA rice and the materials and colors of a 1984 terminal. The wallpaper and preview are original assets; they do not copy a logo, mascot, room, computer, or show artwork.

![Desktop preview](assets/tva-crt-desktop-preview.png)

## Configuration layout

```text
/etc/nixos/
|-- configuration.nix
|-- hardware-configuration.nix     # machine-generated; preserve the real file
|-- modules/
|   |-- system.nix                 # kernel, memory, network, audio, services
|   |-- desktop.nix                # X11, i3, fonts, input, MIME integration
|   |-- programs.nix               # applications, GameMode, direnv, editors
|   |-- theme.nix                  # i3 and all visual application settings
|   `-- scripts.nix                # packaged scripts and runtime dependencies
|-- scripts/
|   |-- tva-idle-off.sh            # disables X11 blanking and DPMS
|   |-- tva-dev.sh                 # project/toolchain detector and launcher
|   |-- tva-build.sh               # high-priority parallel build wrapper
|   `-- ...                        # lock, display, network, power, health, etc.
|-- assets/
|   |-- IMAGEGEN-PROMPTS.md
|   |-- tva-crt-blockfield-wallpaper.png
|   `-- tva-crt-desktop-preview.png
`-- archive/
    `-- configuration.nix.pre-tva  # original pre-rewrite configuration
```

## Hardware file: do not skip this

The Windows folder does not contain `hardware-configuration.nix`. Preserve the file generated on the actual NixOS computer. Never copy one from another machine.

If replacing `/etc/nixos` with this folder, save and restore the real file:

```bash
sudo cp /etc/nixos/hardware-configuration.nix "$HOME/hardware-configuration.nix.backup"
# Copy this configuration into /etc/nixos, then restore:
sudo cp "$HOME/hardware-configuration.nix.backup" /etc/nixos/hardware-configuration.nix
```

## Validate, boot, switch, and roll back

Run these commands on the NixOS machine from the directory containing `configuration.nix`:

```bash
# Evaluate and build without activating anything.
sudo nixos-rebuild dry-build --show-trace -I nixos-config="$PWD/configuration.nix"

# Add the result to the boot menu without changing the live session.
sudo nixos-rebuild boot --show-trace -I nixos-config="$PWD/configuration.nix"

# Activate only after the dry build succeeds.
sudo nixos-rebuild switch --show-trace -I nixos-config="$PWD/configuration.nix"
```

Once installed as `/etc/nixos`, the shorter commands work:

```bash
sudo nixos-rebuild dry-build --show-trace
sudo nixos-rebuild boot
sudo nixos-rebuild switch
```

`nixos-rebuild-safe` performs a dry build first and asks before switching.

Roll back the active generation:

```bash
sudo nixos-rebuild switch --rollback
```

If i3 cannot start, select the previous NixOS generation in the systemd-boot menu.

## Locking and monitor power

Automatic locking is completely disabled. The configuration removes `xss-lock`; suspend and idle time do not invoke `i3lock`.

At every i3 start/reload and after display reconfiguration, `tva-idle-off` applies:

```bash
xset s off
xset -dpms
xset s noblank
```

Locking remains available manually through `Super+X` and the confirmed power menu.

Verify the live policy inside i3:

```bash
xset q
pgrep -a xss-lock || echo "No automatic lock daemon"
```

Expected results are a screen-saver timeout of `0`, DPMS disabled, and no `xss-lock` process.

## Performance policy

The system uses a fast but safe on-demand profile:

- Latest kernel and `scx_bpfland`, with normal Linux scheduling as the fallback.
- zram using zstd, sized for a machine with 16 GB RAM or less.
- BBR/FQ networking, IRQ balancing, periodic trim, PipeWire, RTKit, and current AMD firmware.
- Parallel Nix builds with automatic job count and all available cores.
- No disabled CPU vulnerability mitigations, unsafe kernel flags, permanent performance governor, or forced GPU clocks while idle.
- Picom has no blur, shadows, or rounded-corner processing. Fullscreen applications can bypass composition.
- Three small Polybar processes run only on the primary monitor; their update intervals are deliberately low-frequency.

For maximum game performance, use this Steam launch option:

```text
gamemoderun mangohud %command%
```

GameMode temporarily requests the performance CPU governor and AMD high-performance GPU profile, then restores normal behavior after the game exits.

### High-priority builds

`tva-build` gives a build maximum user-level CPU and I/O weight and exports parallelism settings for Make, CMake, Cargo, and uv. It does not change clocks permanently.

```bash
tva-build cargo build --release
tva-build cmake --build build
tva-build nix build
tva-build npm run build
```

If no user systemd manager exists, such as in some rescue or SSH sessions, the command still runs with the parallel-build environment variables.

## One-click development environments

Open **TVA Dev Environment** from Rofi or press `Super+Shift+D`. Select a project folder; the setup opens visibly in Kitty so first-time downloads and errors are not hidden.

You can also run it directly:

```bash
tva-dev /path/to/project
```

### Detection

The launcher combines every stack it detects:

| Marker | Toolchain |
|---|---|
| `package.json` | Node.js, TypeScript, pnpm, Bun |
| `pyproject.toml`, `requirements*.txt`, `Pipfile` | Python, uv, Ruff, Pyright, Pipenv |
| `Cargo.toml` | Rust, Cargo, rust-analyzer |
| `go.mod` | Go, gopls, Delve |
| CMake, Meson, or C/C++ source | GCC, Clang, CMake, Ninja, GDB |
| Maven or Gradle files | JDK, Maven, Gradle |
| `.csproj`, `.fsproj`, `.sln` | .NET SDK |
| `Gemfile` | Ruby and Bundler |
| `composer.json` | PHP and Composer |
| Lua source or `.luarc.json` | Lua, LuaRocks, language server |
| Other Nix files | nixd, nixfmt, Statix, deadnix |

For an empty or unknown project, a checklist allows one or more stacks. A second field accepts validated Nixpkgs attribute names, such as `zig zls` or `ocaml dune`.

### Generated files and trust model

When the project has no environment, the launcher creates:

```text
.tva-dev/shell.nix
.envrc
```

The generated environment is non-flake and uses `nix-direnv` caching. The first activation may download a large toolchain; later directory entries reuse the cached environment.

Existing `.envrc`, `shell.nix`, `default.nix`, and `flake.nix` files are never overwritten. Project-controlled environments require explicit trust. If a previously allowed environment changes, direnv blocks it and the launcher asks before allowing the new content.

Repository-controlled dependency commands always require a separate `RUN` confirmation. Depending on the project, the offered command can include:

- `npm ci`, pnpm, Yarn, or Bun install.
- `uv sync`, requirements installation, or Pipenv.
- `cargo fetch` or `go mod download`.
- `dotnet restore`, Gradle, or Maven dependency resolution.
- Bundler or Composer install.

Choosing `SKIP` still opens VS Code inside the prepared toolchain.

## Visual system

The UI uses square one-pixel geometry and this shared palette:

| Role | Color |
|---|---|
| Background | `#0e0a08` |
| Panel | `#18110d` |
| Raised surface | `#251a14` |
| Text | `#d2bea0` |
| Muted text | `#9f825e` |
| Phosphor amber | `#d7a15d` |
| Active orange | `#c8792c` |
| Dusty mauve | `#70585d` |
| Muted olive | `#66654a` |
| Rust | `#82401f` |

IBM Plex Mono is the primary interface and terminal font, with JetBrainsMono Nerd Font retained as a symbol fallback.

The three Polybar panels are intentionally separate:

- Left: numbered i3 workspaces.
- Center: date and time.
- Right: CPU, memory, network, volume, Bluetooth power state, tray, and power menu.

Stock Picom provides short open/close fades. There is no animation fork, blur, shadow, or workspace zoom/slide effect.

The palette and square geometry cover i3, Polybar, Rofi, Kitty, Dunst, i3lock, Picom, GTK, Qt, tmux, Starship, Neovim, btop, Yazi, Lazygit, ncspot, Flameshot, and Fastfetch.

## Keybindings

Press `Super+F1` for the searchable live list.

| Shortcut | Action |
|---|---|
| `Super+Enter` | Kitty with persistent tmux session |
| `Super+Space` | Rofi application launcher |
| `Super+Q` or `Alt+F4` | Close focused window |
| `Super+W` | Firefox |
| `Super+E` | Yazi |
| `Super+Shift+E` | Thunar |
| `Super+H/J/K/L` | Focus windows |
| `Super+Shift+H/J/K/L` | Move windows |
| `Super+1..0` | Workspaces 01-10 |
| `Super+A/S/D` | Terminal, Python, and btop scratchpads |
| `Super+G/N/M` | Lazygit, Neovim, and music scratchpads |
| `Super+V` | Clipboard history |
| `Super+Shift+N` | Network menu |
| `Super+Shift+B` | Bluetooth menu |
| `Super+Shift+D` | Detect and open a development environment |
| `Super+X` | Manual lock |
| `Super+Escape` | Confirmed power/session menu |
| `Super+Ctrl+E` | Open this configuration |
| `Super+Ctrl+R` | Safe dry build and rebuild |
| `Super+Shift+F1` | System health report |

## Monitor layout

`tva-display` preserves the existing profile:

- `DisplayPort-0`: 1920x1080 at 180 Hz, primary.
- `HDMI-A-0`: 1920x1080 at 74.97 Hz, to the right.

If either connector name changes, the script falls back to `xrandr --auto` and reapplies the no-blanking policy rather than leaving an unusable session.

## Runtime validation

After the first switch, run:

```bash
nixos-health
systemctl --failed
journalctl -b -p err
gamemoded -t
zramctl
vulkaninfo --summary
vainfo
xset q
i3-msg -t get_tree
pgrep -a polybar
```

Expected desktop-specific results:

- Exactly three Polybar processes: `tva-left`, `tva-center`, and `tva-right`.
- No `xss-lock` process.
- Screen-saver timeout zero and DPMS disabled.
- Bluetooth available but powered off after boot until requested.
- Picom active during normal use and bypassed by eligible fullscreen windows.

## Troubleshooting

- **Evaluation says `hardware-configuration.nix` is missing:** restore the machine-generated file before rebuilding.
- **A package attribute is unavailable:** run `tva-dev` again and choose a valid attribute from the active Nixpkgs channel; existing project files are not overwritten.
- **An existing `.envrc` is blocked:** inspect it, then run `direnv allow` only when it is trusted.
- **A monitor still blanks:** run `tva-idle-off`, then check `xset q` from inside the graphical i3 session.
- **The bars are missing:** run `tva-polybar` in Kitty and inspect `polybar --list-monitors`.
- **The new generation fails at runtime:** use `sudo nixos-rebuild switch --rollback` or select the previous boot generation.

Nix is unavailable in the Windows authoring environment, so the final NixOS evaluation and runtime checks must be performed on the actual NixOS machine.
