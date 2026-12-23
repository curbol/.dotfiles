#!/bin/bash

# Makes ~/.claude-work the only Claude Code config directory, ~/.claude.
# Run once on each work Mac, with every Claude Code session closed. The previous
# directories are kept in ~/.claude-backup-<timestamp>.

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
old="$HOME/.claude"
work="$HOME/.claude-work"

if [[ ! -d "$work" || -L "$work" ]]; then
  echo "Nothing to migrate: $work is not a directory." >&2
  exit 1
fi
if ps -axo comm= | grep -qE '(^|/)claude$'; then
  echo "Close every Claude Code session first. Still running:" >&2
  ps -axo pid=,comm= | grep -E '[ /]claude$' >&2
  exit 1
fi

backup="$HOME/.claude-backup-$(date +%Y%m%d-%H%M%S)"
mkdir "$backup"
echo "Backing up to $backup"
cp -cR "$work" "$backup/claude-work" # -c clones on APFS, so this takes no extra space
[[ -e "$old" ]] && mv "$old" "$backup/claude"
[[ -e "$HOME/.claude.json" ]] && mv "$HOME/.claude.json" "$backup/claude.json"

echo "Moving $work to $old"
mv "$work" "$old"
mv "$old/.claude.json" "$HOME/.claude.json"

# Some work skills only link to the previous ~/.claude, and would now link to
# themselves. The links to a removed hook are dead.
for link in "$old"/skills/* "$old"/hooks/*; do
  if [[ -L "$link" && ! -e "$link" ]]; then
    rm "$link"
  fi
done

echo "Copying skills, rules and sessions that only the previous ~/.claude had"
for dir in skills rules projects; do
  if [[ -d "$backup/claude/$dir" ]]; then
    mkdir -p "$old/$dir"
    rsync -a --ignore-existing --exclude=/synced --exclude=/.trash "$backup/claude/$dir/" "$old/$dir/"
  fi
done

# Both directories can have a memory index for the same project.
for index in "$backup"/claude/projects/*/memory/MEMORY.md; do
  [[ -e "$index" ]] || continue
  dest="$old/projects/${index#"$backup/claude/projects/"}"
  missing=$(grep -vxFf "$dest" "$index" || true)
  [[ -n "$missing" ]] && printf '\n%s\n' "$missing" >>"$dest"
done

echo "Updating saved paths"
for file in "$old"/plugins/{installed_plugins,known_marketplaces}.json \
  "$old"/GLOBAL_MEMORY.md "$old"/memory/*.md "$old"/projects/*/memory/*.md; do
  [[ -f "$file" ]] && perl -pi -e 's/\.claude-work\b/.claude/g' "$file"
done

ln -sfn "$DOTFILES_DIR/.claude/settings.work.json" "$old/settings.work.json"
bash "$DOTFILES_DIR/setup.sh"

echo
echo "Done. Start claude and check /status for the work account, then /mcp for servers to sign in to again."
echo "Once everything works, delete $backup"
