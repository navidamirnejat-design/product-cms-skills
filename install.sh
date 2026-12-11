#!/usr/bin/env sh
# Install the Product & CMS Engineering skills into an OpenCode skills directory.
#
# Usage:
#   ./install.sh copy            # copy folders (default)
#   ./install.sh link            # symlink folders (live edits)
#   ./install.sh copy --force    # replace existing folders
#   OPENCODE_SKILLS_DIR=/path ./install.sh copy
#
# The default target is ~/.config/opencode/skills.

set -eu

MODE="${1:-copy}"
FORCE="${2:-}"
TARGET="${OPENCODE_SKILLS_DIR:-$HOME/.config/opencode/skills}"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ "$MODE" != "copy" ] && [ "$MODE" != "link" ]; then
  echo "Usage: ./install.sh [copy|link] [--force]" >&2
  exit 1
fi

if [ "$FORCE" != "" ] && [ "$FORCE" != "--force" ]; then
  echo "Unknown option: $FORCE (expected --force)" >&2
  exit 1
fi

SKILLS="
cms-engineering
october-cms-engineering
statamic-engineering
craft-cms-engineering
wagtail-engineering
payload-cms-engineering
directus-engineering
emdash-engineering
winter-cms-engineering
custom-cms-php-laravel
custom-cms-typescript
custom-cms-python-django
custom-cms-go
custom-cms-rust
custom-cms-dotnet
custom-cms-other-stacks
wordpress-theme-engineering
wordpress-plugin-engineering
html-template-engineering
marketplace-script-engineering
"

mkdir -p "$TARGET"

installed=0
skipped=0

for skill in $SKILLS; do
  src="$SCRIPT_DIR/$skill"
  dst="$TARGET/$skill"

  if [ ! -f "$src/SKILL.md" ]; then
    echo "skip: $skill (missing SKILL.md)" >&2
    skipped=$((skipped + 1))
    continue
  fi

  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ "$FORCE" = "--force" ]; then
      rm -rf "$dst"
    else
      echo "skip: $skill (already exists; use --force to replace)"
      skipped=$((skipped + 1))
      continue
    fi
  fi

  if [ "$MODE" = "copy" ]; then
    cp -R "$src" "$dst"
  else
    ln -s "$src" "$dst"
  fi
  echo "$MODE: $skill"
  installed=$((installed + 1))
done

echo
echo "Installed: $installed   Skipped: $skipped"
echo "Target:    $TARGET"
echo
echo "Start a new OpenCode session so the skill descriptions are discovered."
