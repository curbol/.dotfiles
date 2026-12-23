#!/bin/bash

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/.config/zsh/scripts/ostype.sh"

COLOR_RESET='\033[0m'
COLOR_GREEN='\033[38;2;123;167;124m'
COLOR_BLUE='\033[38;2;120;155;141m'

log() { echo -e "${COLOR_GREEN}==>${COLOR_RESET} $1"; }

# tsh must match the Teleport proxy's major and minor version, and Homebrew's
# teleport formula follows Teleport's newest release instead. This installs
# Teleport's own build at the proxy's version; after that, tsh keeps itself on
# the proxy's version through Teleport's client tool auto-update.
install_tsh() {
  local app="$HOME/Applications/tsh.app"
  [[ -d "$app" ]] && return

  local proxy="gladly.teleport.sh"
  local arch="arm64"
  [[ $is_mac_intel -eq 1 ]] && arch="universal"

  local version
  version=$(curl -fsSL "https://$proxy/webapi/find" | jq -r '.auto_update.tools_version')
  log "Installing tsh $version..."

  local tmp
  tmp=$(mktemp -d)
  curl -fsSL "https://cdn.teleport.dev/teleport-v$version-darwin-$arch-bin.tar.gz" |
    tar -xz -C "$tmp" teleport/tsh.app
  mkdir -p "$HOME/Applications" "$HOME/.local/bin"
  mv "$tmp/teleport/tsh.app" "$app"
  ln -sfn "$app/Contents/MacOS/tsh" "$HOME/.local/bin/tsh"
}

if [[ $is_mac_os -eq 1 ]]; then
  log "Installing work tools..."
  brew bundle --file="$DOTFILES_DIR/Brewfile.work"
  install_tsh
  ln -sfn "$DOTFILES_DIR/.finicky.js" "$HOME/.finicky.js"

elif [[ $is_linux -eq 1 ]]; then
  log "Installing work tools..."
  sudo pacman -S --noconfirm --needed terraform kubectl aws-cli
fi

log "Enabling work Claude Code settings..."
mkdir -p "$HOME/.claude"
ln -sfn "$DOTFILES_DIR/.claude/settings.work.json" "$HOME/.claude/settings.work.json"
bash "$DOTFILES_DIR/setup.sh"

echo -e "${COLOR_BLUE}Work install complete!${COLOR_RESET}"
