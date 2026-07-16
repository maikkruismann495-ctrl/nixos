project_dir="${1:-}"

fail() {
  notify-send -u critical 'Dev environment' "$1" 2>/dev/null || true
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

confirm() {
  local prompt="$1"
  local answer

  answer=$(printf 'CANCEL\nCONTINUE\n' | rofi -dmenu -i -p "$prompt")
  [[ "$answer" == 'CONTINUE' ]]
}

has_file() {
  [[ -f "$project_dir/$1" ]]
}

has_glob() {
  find "$project_dir" -maxdepth 1 -type f -name "$1" -print -quit | grep -q .
}

add_unique() {
  local value="$1"
  shift
  local existing

  for existing in "$@"; do
    [[ "$existing" == "$value" ]] && return 1
  done
  return 0
}

if [[ -z "$project_dir" ]]; then
  project_dir=$(yad \
    --file \
    --directory \
    --title='Choose project directory' \
    --width=900 \
    --height=650 2>/dev/null) || exit 0
fi

[[ -d "$project_dir" ]] || fail "Directory does not exist: $project_dir"
project_dir=$(realpath "$project_dir")

# Launch GUI-initiated setup in a visible terminal so first-time Nix downloads
# and any dependency errors are never hidden.
if [[ -z "${TVA_DEV_TERMINAL:-}" && ! -t 1 ]]; then
  exec kitty \
    --class=tva_dev \
    --title='DEV SETUP' \
    --directory="$project_dir" \
    -e env TVA_DEV_TERMINAL=1 "$0" "$project_dir"
fi

cd "$project_dir" || fail "Cannot enter project directory: $project_dir"

managed_dir="$project_dir/.tva-dev"
managed_shell="$managed_dir/shell.nix"
managed_envrc='use nix ./.tva-dev/shell.nix'
environment_is_controlled=false
needs_direnv_allow=false

if [[ -f .envrc ]]; then
  current_envrc=$(tr -d '\r\n' < .envrc)
  if [[ "$current_envrc" == "$managed_envrc" && -f "$managed_shell" ]]; then
    environment_is_controlled=true
  elif ! confirm 'Trust existing .envrc?'; then
    printf 'Existing .envrc was left unchanged.\n'
    exit 0
  else
    needs_direnv_allow=true
  fi
elif [[ -f shell.nix ]]; then
  confirm 'Use existing shell.nix?' || exit 0
  printf 'use nix ./shell.nix\n' > .envrc
  needs_direnv_allow=true
elif [[ -f default.nix ]]; then
  confirm 'Use existing default.nix?' || exit 0
  printf 'use nix ./default.nix\n' > .envrc
  needs_direnv_allow=true
elif [[ -f flake.nix ]]; then
  confirm 'Use existing flake.nix?' || exit 0
  printf 'use flake\n' > .envrc
  needs_direnv_allow=true
elif [[ -f "$managed_shell" ]]; then
  confirm 'Use existing .tva-dev/shell.nix?' || exit 0
  printf '%s\n' "$managed_envrc" > .envrc
  needs_direnv_allow=true
else
  stacks=()

  add_stack() {
    local stack="$1"
    if add_unique "$stack" "${stacks[@]}"; then
      stacks+=("$stack")
    fi
  }

  has_file package.json && add_stack node
  if has_file pyproject.toml || has_file requirements.txt || has_file requirements-dev.txt || has_file Pipfile; then
    add_stack python
  fi
  has_file Cargo.toml && add_stack rust
  has_file go.mod && add_stack go
  if has_file CMakeLists.txt || has_file meson.build || has_glob '*.c' || has_glob '*.cc' || has_glob '*.cpp'; then
    add_stack cpp
  fi
  if has_file pom.xml || has_file build.gradle || has_file build.gradle.kts || has_file gradlew; then
    add_stack java
  fi
  if has_glob '*.csproj' || has_glob '*.fsproj' || has_glob '*.sln'; then
    add_stack dotnet
  fi
  has_file Gemfile && add_stack ruby
  has_file composer.json && add_stack php
  if has_file .luarc.json || has_glob '*.lua'; then
    add_stack lua
  fi
  has_glob '*.nix' && add_stack nix

  custom_packages=()
  if [[ ${#stacks[@]} -eq 0 ]]; then
    stack_selection=$(yad \
      --list \
      --checklist \
      --title='Select development stacks' \
      --text='No known project markers were found. Select one or more toolchains.' \
      --width=760 \
      --height=560 \
      --column='Use':CHK \
      --column='Stack' \
      --column='Includes' \
      FALSE node 'Node.js, TypeScript, pnpm, Bun' \
      FALSE python 'Python, uv, Ruff, Pyright' \
      FALSE rust 'Rust, Cargo, rust-analyzer' \
      FALSE go 'Go, gopls, Delve' \
      FALSE cpp 'GCC, Clang, CMake, Ninja, GDB' \
      FALSE java 'JDK, Maven, Gradle' \
      FALSE dotnet '.NET SDK' \
      FALSE ruby 'Ruby, Bundler' \
      FALSE php 'PHP, Composer' \
      FALSE lua 'Lua, LuaRocks, language server' \
      FALSE nix 'nixd, nixfmt, Statix, deadnix' \
      --print-column=2 \
      --separator=' ' \
      --button='Cancel:1' \
      --button='Create:0') || exit 0

    read -r -a stacks <<<"$stack_selection"

    custom_input=$(yad \
      --entry \
      --title='Optional Nixpkgs packages' \
      --text='Optional: space-separated Nixpkgs attribute names, for example zig zls or ocaml dune.' \
      --button='Skip:1' \
      --button='Add:0' 2>/dev/null) || custom_input=''

    for attribute in $custom_input; do
      if [[ ! "$attribute" =~ ^[A-Za-z_][A-Za-z0-9_.-]*$ ]]; then
        fail "Invalid Nixpkgs attribute: $attribute"
      fi
      custom_packages+=("$attribute")
    done
  fi

  if [[ ${#stacks[@]} -eq 0 && ${#custom_packages[@]} -eq 0 ]]; then
    fail 'No development stack was selected.'
  fi

  packages=()
  add_package() {
    local package="$1"
    if add_unique "$package" "${packages[@]}"; then
      packages+=("$package")
    fi
  }

  for stack in "${stacks[@]}"; do
    case "$stack" in
      node)
        for package in nodejs pnpm bun typescript typescript-language-server; do add_package "$package"; done
        ;;
      python)
        for package in python3 uv ruff pyright pipenv; do add_package "$package"; done
        ;;
      rust)
        for package in rustc cargo rust-analyzer; do add_package "$package"; done
        ;;
      go)
        for package in go gopls delve; do add_package "$package"; done
        ;;
      cpp)
        for package in gcc clang clang-tools cmake ninja gnumake pkg-config gdb; do add_package "$package"; done
        ;;
      java)
        for package in jdk maven gradle; do add_package "$package"; done
        ;;
      dotnet)
        add_package dotnet-sdk
        ;;
      ruby)
        add_package ruby
        add_package rubyPackages.bundler
        ;;
      php)
        add_package php
        add_package phpPackages.composer
        ;;
      lua)
        for package in lua luarocks lua-language-server; do add_package "$package"; done
        ;;
      nix)
        for package in nixd nixfmt-rfc-style statix deadnix; do add_package "$package"; done
        ;;
      *)
        fail "Unknown stack identifier: $stack"
        ;;
    esac
  done

  for package in "${custom_packages[@]}"; do
    add_package "$package"
  done

  mkdir -p "$managed_dir"
  temporary_shell="$managed_dir/shell.nix.tmp"

  {
    printf '%s\n' '{ pkgs ? import <nixpkgs> {} }:'
    printf '%s\n' 'pkgs.mkShell {'
    printf '%s\n' '  packages = with pkgs; ['
    for package in "${packages[@]}"; do
      printf '    %s\n' "$package"
    done
    printf '%s\n' '  ];'
    printf '%s\n' "  shellHook = ''"
    printf '%s\n' '    export DOTNET_CLI_TELEMETRY_OPTOUT=1'
    printf '%s\n' "    export UV_PROJECT_ENVIRONMENT=\"\$PWD/.venv\""
    printf '%s\n' '    printf "dev environment ready\\n"'
    printf '%s\n' "  '';"
    printf '%s\n' '}'
  } > "$temporary_shell"

  if ! nix-instantiate "$temporary_shell" >/dev/null; then
    rm -f "$temporary_shell"
    fail 'The generated shell could not be evaluated. Review the package names above.'
  fi

  mv "$temporary_shell" "$managed_shell"
  printf '%s\n' "$managed_envrc" > .envrc
  environment_is_controlled=true
  needs_direnv_allow=true
fi

if [[ "$environment_is_controlled" != true ]]; then
  printf 'Activating a project-controlled Nix environment.\n'
fi

printf '\nPreparing toolchain. The first run may download Nix packages.\n'
if [[ "$needs_direnv_allow" == true ]]; then
  direnv allow "$project_dir"
elif ! direnv exec "$project_dir" true; then
  confirm 'Environment changed. Trust new contents?' || exit 0
  direnv allow "$project_dir"
fi
direnv exec "$project_dir" true || fail 'The project environment failed to activate.'

offer_dependency_install() {
  local label="$1"
  local command="$2"
  local answer

  answer=$(printf 'SKIP\nRUN\n' | rofi -dmenu -i -p "Dependencies: $label")
  if [[ "$answer" == 'RUN' ]]; then
    printf '\nRunning: %s\n' "$command"
    direnv exec "$project_dir" bash -c "$command"
  fi
}

if has_file pnpm-lock.yaml; then
  offer_dependency_install 'pnpm install' 'pnpm install --frozen-lockfile'
elif has_file package-lock.json; then
  offer_dependency_install 'npm ci' 'npm ci'
elif has_file yarn.lock; then
  offer_dependency_install 'Yarn install' 'corepack yarn install --immutable'
elif has_file bun.lock || has_file bun.lockb; then
  offer_dependency_install 'Bun install' 'bun install --frozen-lockfile'
elif has_file package.json; then
  offer_dependency_install 'npm install' 'npm install'
fi

if has_file uv.lock; then
  offer_dependency_install 'uv sync' 'uv sync --frozen'
elif has_file pyproject.toml; then
  offer_dependency_install 'uv sync' 'uv sync'
elif has_file requirements.txt; then
  offer_dependency_install 'Python requirements' 'uv venv --allow-existing .venv && uv pip install --python .venv/bin/python -r requirements.txt'
elif has_file Pipfile; then
  offer_dependency_install 'Pipenv install' 'pipenv install --dev'
fi

has_file Cargo.toml && offer_dependency_install 'Cargo fetch' 'cargo fetch'
has_file go.mod && offer_dependency_install 'Go modules' 'go mod download'

if has_glob '*.csproj' || has_glob '*.fsproj' || has_glob '*.sln'; then
  offer_dependency_install '.NET restore' 'dotnet restore'
fi

if has_file gradlew; then
  offer_dependency_install 'Gradle dependencies' './gradlew --no-daemon dependencies'
elif has_file build.gradle || has_file build.gradle.kts; then
  offer_dependency_install 'Gradle dependencies' 'gradle --no-daemon dependencies'
elif has_file mvnw; then
  offer_dependency_install 'Maven dependencies' './mvnw dependency:go-offline'
elif has_file pom.xml; then
  offer_dependency_install 'Maven dependencies' 'mvn dependency:go-offline'
fi

has_file Gemfile && offer_dependency_install 'Bundler install' 'bundle install'
has_file composer.json && offer_dependency_install 'Composer install' 'composer install'

notify-send 'Dev environment' "Ready: $(basename "$project_dir")" 2>/dev/null || true
exec direnv exec "$project_dir" code --new-window "$project_dir"
