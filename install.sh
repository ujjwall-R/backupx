#!/bin/sh
set -eu

repository="ujjwall-R/backupx"
script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd -P)
source_binary="$script_dir/backupx"
install_dir="$HOME/.local/bin"

download_latest_release() {
  system=$(uname -s)
  machine=$(uname -m)

  case "$system" in
    Darwin) platform=macos ;;
    Linux) platform=linux ;;
    *)
      printf 'Automatic installation is not supported on %s.\n' "$system" >&2
      exit 1
      ;;
  esac

  case "$machine" in
    x86_64|amd64) architecture=X64 ;;
    arm64|aarch64) architecture=ARM64 ;;
    *)
      printf 'Automatic installation is not supported on %s.\n' "$machine" >&2
      exit 1
      ;;
  esac

  archive="backupx-${platform}-${architecture}.tar.gz"
  temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/backupx-install.XXXXXX")
  trap 'rm -rf "$temp_dir"' EXIT

  release_url="https://github.com/${repository}/releases/latest/download/${archive}"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 "$release_url" -o "$temp_dir/$archive"
  elif command -v wget >/dev/null 2>&1; then
    wget -q "$release_url" -O "$temp_dir/$archive"
  else
    printf 'curl or wget is required to download the release.\n' >&2
    exit 1
  fi
  tar -xzf "$temp_dir/$archive" -C "$temp_dir"
  source_binary="$temp_dir/backupx"
}

if [ "${1:-}" = --latest ]; then
  download_latest_release
elif [ ! -f "$source_binary" ]; then
  printf 'Could not find backupx beside this installer: %s\n' "$source_binary" >&2
  printf 'For one-command installation, run this script with --latest.\n' >&2
  exit 1
fi

mkdir -p "$install_dir"
install -m 755 "$source_binary" "$install_dir/backupx"

add_startup_line() {
  startup_file=$1
  path_line=$2
  touch "$startup_file"
  if ! grep -Fqx "$path_line" "$startup_file"; then
    printf '\n%s\n' "$path_line" >> "$startup_file"
  fi
}

shell_name=$(basename "${SHELL:-}")
case "$shell_name" in
  zsh)
    path_line='case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
    add_startup_line "$HOME/.zprofile" "$path_line"
    add_startup_line "$HOME/.zshrc" "$path_line"
    ;;
  bash)
    if [ -f "$HOME/.bash_profile" ]; then
      startup_file="$HOME/.bash_profile"
    else
      startup_file="$HOME/.profile"
    fi
    path_line='case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
    add_startup_line "$startup_file" "$path_line"
    add_startup_line "$HOME/.bashrc" "$path_line"
    ;;
  fish)
    startup_dir="$HOME/.config/fish/conf.d"
    startup_file="$startup_dir/backupx.fish"
    path_line='if not contains -- "$HOME/.local/bin" $PATH; set -gx PATH "$HOME/.local/bin" $PATH; end'
    mkdir -p "$startup_dir"
    add_startup_line "$startup_file" "$path_line"
    ;;
  *)
    path_line='case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac'
    add_startup_line "$HOME/.profile" "$path_line"
    ;;
esac

printf 'Installed backupx to %s/backupx\n' "$install_dir"
printf 'Open a new terminal window, then run: backupx <file path>\n'
