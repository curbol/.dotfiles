#!/bin/bash

# Color definitions - Gruvbox-ish palette
COLOR_RESET='\033[0m'
COLOR_GREEN='\033[38;2;123;167;124m' # Sage Green: #7ba77c
COLOR_YELLOW='\033[38;2;209;139;22m' # Golden Amber: #d18b16
COLOR_RED='\033[38;2;207;83;83m'     # Coral Red: #cf5353
COLOR_BLUE='\033[38;2;120;155;141m'  # Seafoam Teal: #789b8d
COLOR_CYAN='\033[38;2;205;123;144m'  # Dusty Rose: #cd7b90

# Source the OS detection script
source "$(cd "$(dirname "$0")" && pwd)/.config/zsh/scripts/ostype.sh"

# Initialize flags
force_overwrite_copy=0

# Parse command-line options
while [[ $# -gt 0 ]]; do
  case "$1" in
  --force)
    force_overwrite_copy=1
    echo -e "${COLOR_YELLOW}Force overwrite enabled for copied files.${COLOR_RESET}"
    ;;
  *)
    echo -e "${COLOR_RED}Unknown option:${COLOR_RESET} $1"
    echo "Usage: sh setup.sh [--force]"
    exit 1
    ;;
  esac
  shift
done

# Paths of dotfiles to symlink relative to the dotfiles directory
linkfiles=(
  ".claude/CLAUDE.md"
  ".claude/RTK.md"
  ".claude/keybindings.json"
  ".claude/statusline-command.sh"
  ".claude/skills/audit-command"
  ".claude/skills/coordinating-sessions"
  ".claude/skills/grooming-an-epic"
  ".claude/skills/longrun"
  ".claude/skills/pr-walkthrough"
  ".claude/skills/showing-code"
  ".claude/skills/work-monitor"
  ".config/ghostty/config"
  ".config/starship.toml"
  ".config/tmux/tmux.conf"
  ".config/zsh/.zsh_plugins.txt"
  ".config/zsh/.zshrc"
  ".config/zsh/scripts/jump.sh"
  ".config/zsh/scripts/ostype.sh"
  ".gitconfig"
  ".gitignore"
  ".ideavimrc"
  ".markdownlint.jsonc"
  ".npmrc"
  ".orca/keybindings.json"
  ".zshenv"
  ".config/mise/config.toml"
  ".local/bin/code-sweep"
)

# macOS-only symlinks
if [[ $is_mac_os -eq 1 ]]; then
  linkfiles+=(
    ".config/aerospace/aerospace.toml"
    ".config/borders/bordersrc"
    ".config/ghostty/theme.conf"
    ".local/bin/chrome-profile-swap"
    "Library/LaunchAgents/com.curbol.code-sweep.plist"
  )
fi

# Linux-only symlinks
if [[ $is_linux -eq 1 ]]; then
  linkfiles+=(
    ".config/ghostty/linux.conf"
    ".config/systemd/user/code-sweep.service"
    ".config/systemd/user/code-sweep.timer"
    ".config/hypr/autostart.lua"
    ".config/hypr/hyprsunset.conf"
    ".config/hypr/input.lua"
    ".config/hypr/monitors.lua"
    ".config/pacman/makepkg.conf"
    ".config/environment.d/path.conf"
    ".config/wireplumber/wireplumber.conf.d/50-disable-bt-source.conf"
    ".config/wireplumber/wireplumber.conf.d/51-bluetooth-sink-takes-default.conf"
    ".local/share/wireplumber/scripts/bluetooth-sink-takes-default.lua"
    ".local/bin/gamescope-auto"
    ".local/bin/omarchy-drift"
  )
fi

# Paths of dotfiles to copy relative to the dotfiles directory
copyfiles=(
  ".config/zsh/.zshrc.local"
  ".config/gladmin/config.yaml"
  ".gitconfig_local"
)

# Default jump marks as "name:path", with the path relative to $HOME
marks=(
  "code:code"
  "config:.config"
  "dotfiles:code/.dotfiles"
  "home:"
  "notes:code/notes"
  "nvim:.config/nvim"
)

create_symlink() {
  local src=$1
  local dest=$2

  # Create the parent directory of the destination if it doesn't exist
  mkdir -p "$(dirname "$dest")"

  # Remove the destination file if it already exists
  if [[ -e "$dest" || -L "$dest" ]]; then
    echo -e "${COLOR_RED}Removing existing file:${COLOR_RESET} $dest"
    rm -rf "$dest"
  fi

  # Create the symlink
  echo -e "${COLOR_GREEN}Creating symlink:${COLOR_RESET} $dest ${COLOR_CYAN}->${COLOR_RESET} $src"
  ln -s "$src" "$dest"
}

copy_file() {
  local src=$1
  local dest=$2
  local force_overwrite=$3

  # Create the parent directory of the destination if it doesn't exist
  mkdir -p "$(dirname "$dest")"

  if [[ -e "$dest" ]]; then
    if [[ "$force_overwrite" -eq 1 ]]; then
      echo -e "${COLOR_RED}Removing existing file (force overwrite):${COLOR_RESET} $dest"
      rm -rf "$dest"
      echo -e "${COLOR_GREEN}Copying file:${COLOR_RESET} $src ${COLOR_CYAN}->${COLOR_RESET} $dest"
      cp -r "$src" "$dest"
    else
      echo -e "${COLOR_YELLOW}Skipping copy:${COLOR_RESET} $dest already exists. Use --force to overwrite."
    fi
  else
    echo -e "${COLOR_GREEN}Copying file:${COLOR_RESET} $src ${COLOR_CYAN}->${COLOR_RESET} $dest"
    cp -r "$src" "$dest"
  fi
}

# Directory containing your dotfiles
dotfiles_dir=$(cd "$(dirname "$0")" && pwd)

# Iterate over the linkfiles array and create symlinks
for file in "${linkfiles[@]}"; do
  src="$dotfiles_dir/$file"
  dest="$HOME/$file"

  create_symlink "$src" "$dest"
done

# Claude Code reads a single user settings file. On work machines, which
# install-work.sh marks by linking settings.work.json, that file is the shared
# settings merged with the work settings. Elsewhere it links to the shared ones.
claude_settings="$HOME/.claude/settings.json"
if [[ -e "$HOME/.claude/settings.work.json" ]]; then
  merged=$(jq -s '.[0] * .[1]' "$dotfiles_dir/.claude/settings.json" "$dotfiles_dir/.claude/settings.work.json") || exit 1
  if [[ -f "$claude_settings" && ! -L "$claude_settings" ]] &&
    ! diff <(jq -S . "$claude_settings") <(jq -S . <<<"$merged"); then
    echo -e "${COLOR_YELLOW}Replacing local changes shown above, saved in:${COLOR_RESET} $claude_settings.bak"
    cp "$claude_settings" "$claude_settings.bak"
  fi
  echo -e "${COLOR_GREEN}Writing merged work settings:${COLOR_RESET} $claude_settings"
  rm -f "$claude_settings"
  printf '%s\n' "$merged" >"$claude_settings"
else
  create_symlink "$dotfiles_dir/.claude/settings.json" "$claude_settings"
fi

# Iterate over the copyfiles array and copy files
for file in "${copyfiles[@]}"; do
  src="$dotfiles_dir/$file"
  dest="$HOME/$file"

  copy_file "$src" "$dest" "$force_overwrite_copy"
done

# Create the default jump marks, leaving any other marks in place
mkdir -p "$HOME/.marks"
for entry in "${marks[@]}"; do
  name="${entry%%:*}"
  target="$HOME/${entry#*:}"
  target="${target%/}"
  echo -e "${COLOR_GREEN}Creating mark:${COLOR_RESET} $name ${COLOR_CYAN}->${COLOR_RESET} $target"
  ln -sfn "$target" "$HOME/.marks/$name"
done

if [[ $is_mac_os -eq 1 ]]; then
  agent="$HOME/Library/LaunchAgents/com.curbol.code-sweep.plist"
  launchctl bootout "gui/$(id -u)" "$agent" 2>/dev/null
  launchctl bootstrap "gui/$(id -u)" "$agent" &&
    echo -e "${COLOR_GREEN}Loaded launch agent:${COLOR_RESET} $agent"
fi

if [[ $is_linux -eq 1 ]]; then
  systemctl --user daemon-reload
  systemctl --user enable --now code-sweep.timer &&
    echo -e "${COLOR_GREEN}Enabled systemd timer:${COLOR_RESET} code-sweep.timer"
fi

echo -e "${COLOR_BLUE}Dotfiles have been processed!${COLOR_RESET}"
