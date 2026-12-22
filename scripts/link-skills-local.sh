#!/usr/bin/env bash
set -euo pipefail

# Fork-local: link this fork's skills into the skill dirs of the agents that
# load them straight from this clone:
#   - ~/.agents/skills: Codex and other Agent Skills-compatible harnesses
#   - ~/.gemini/config/skills: the Antigravity CLI (agy)
#
# It never touches ~/.claude/skills. Claude Code loads the copies in the
# dotfiles repo (see scripts/sync-to-dotfiles.sh), and the upstream
# scripts/link-skills.sh would repoint those links at this clone, so do not run
# that one in this fork.
#
# Which skills are linked is the same manifest sync-to-dotfiles.sh uses, so
# every agent gets the same set. Run sync-to-dotfiles.sh first: it drops
# removed skills from the manifest and adds new ones with --add.
#
# Links into this repo that are no longer wanted (skill removed, renamed, or
# not in the manifest) are pruned. Anything else in those dirs is left alone.

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
MANIFEST="$DOTFILES/common/claude/mattpocock-skills.txt"

[ -s "$MANIFEST" ] || { echo "manifest missing or empty: $MANIFEST" >&2; exit 1; }

for dir in "$HOME/.agents/skills" "$HOME/.gemini/config/skills"; do
  mkdir -p "$dir"

  for entry in "$dir"/*; do
    [ -L "$entry" ] || continue
    case "$(readlink "$entry")" in "$REPO"/skills/*) ;; *) continue ;; esac
    if [ ! -e "$entry" ] || ! grep -qxF "$(basename "$entry")" "$MANIFEST"; then
      rm "$entry"
      echo "removed stale $entry"
    fi
  done

  count=0
  while IFS= read -r name; do
    [ -n "$name" ] || continue
    src="$(find "$REPO/skills" -path "*/$name/SKILL.md" -not -path '*/deprecated/*' -not -path '*/misc/*')"
    [ -n "$src" ] || { echo "skipped $name: not in the fork, run scripts/sync-to-dotfiles.sh" >&2; continue; }
    target="$dir/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "skipped $target: a real file or directory is in the way" >&2
      continue
    fi
    ln -sfn "$(dirname "$src")" "$target"
    count=$((count + 1))
  done < "$MANIFEST"
  echo "linked $count skills into $dir"
done
