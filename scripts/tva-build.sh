if [[ $# -eq 0 ]]; then
  printf 'Usage: tva-build COMMAND [ARGUMENT ...]\n' >&2
  exit 2
fi

jobs=$(nproc)
export MAKEFLAGS="-j${jobs} ${MAKEFLAGS:-}"
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-$jobs}"
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-$jobs}"
export UV_CONCURRENT_BUILDS="${UV_CONCURRENT_BUILDS:-$jobs}"

printf 'High-priority build scope: %s CPU threads\n' "$jobs"

if systemctl --user show-environment >/dev/null 2>&1; then
  exec systemd-run \
    --user \
    --scope \
    --quiet \
    --collect \
    --property=CPUWeight=10000 \
    --property=IOWeight=10000 \
    -- "$@"
fi

# SSH sessions and rescue shells may not have a user systemd manager. The
# command still receives every parallel-build setting in that case.
exec "$@"
