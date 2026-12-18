#!/bin/sh
set -eu

script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd -P)
source_binary="$script_dir/backupx"
install_dir="$HOME/.local/bin"

if [ ! -f "$source_binary" ]; then
  printf 'Could not find backupx beside this installer: %s\n' "$source_binary" >&2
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
