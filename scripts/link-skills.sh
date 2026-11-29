#!/usr/bin/env bash
set -euo pipefail

# Links all skills in this repository into the local skill directories used by
# each agent harness:
#   - ~/.claude/skills: Claude Code
#   - ~/.agents/skills: Codex and other Agent Skills-compatible harnesses
#
# Usage:
#   ./scripts/link-skills.sh [--dest <dir>] [--dry-run] [--unlink] [--force]

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CUSTOM_DESTS=()
HAS_CUSTOM_DEST=0

DRY_RUN=0
UNLINK=0
FORCE=0

usage() {
  cat <<'EOF'
Usage: ./scripts/link-skills.sh [OPTIONS]

Options:
  --dest <dir>  Target directory to link into (repeatable; defaults to
                ~/.claude/skills and ~/.agents/skills)
  --dry-run     Print planned actions without modifying the filesystem
  --unlink      Remove symlinks in target directories that point into this repo
  --force       Overwrite existing non-hstack targets at destination paths
  -h, --help    Show this help message
EOF
}

expand_tilde() {
  local p="$1"
  case "$p" in
    "~")
      printf '%s\n' "$HOME"
      ;;
    "~/"*)
      printf '%s\n' "$HOME/${p#~/}"
      ;;
    *)
      printf '%s\n' "$p"
      ;;
  esac
}

add_dest() {
  local raw="$1"
  if [ -z "$raw" ]; then
    echo "error: --dest requires a non-empty directory path" >&2
    exit 1
  fi
  CUSTOM_DESTS+=("$(expand_tilde "$raw")")
  HAS_CUSTOM_DEST=1
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --dest)
      if [ "$#" -lt 2 ]; then
        echo "error: --dest requires a directory path" >&2
        usage >&2
        exit 1
      fi
      add_dest "$2"
      shift
      ;;
    --dest=*)
      add_dest "${1#--dest=}"
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    --unlink)
      UNLINK=1
      ;;
    --force)
      FORCE=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

if [ "$HAS_CUSTOM_DEST" -eq 1 ]; then
  DESTS=("${CUSTOM_DESTS[@]}")
else
  DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")
fi

resolve_path() {
  local target="$1"
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "$target"
  elif readlink -f "$target" >/dev/null 2>&1; then
    readlink -f "$target"
  else
    echo "$target"
  fi
}

names=()
srcs=()
while IFS= read -r skill_md; do
  [ -n "$skill_md" ] || continue
  src="$(dirname "$skill_md")"
  names+=("$(basename "$src")")
  srcs+=("$src")
done < <(find "$REPO/skills" -mindepth 2 -maxdepth 2 -name SKILL.md -not -path '*/node_modules/*' | LC_ALL=C sort)

if [ "${#names[@]}" -eq 0 ]; then
  echo "error: no skills found under $REPO/skills" >&2
  exit 1
fi

for DEST in "${DESTS[@]}"; do
  if [ -L "$DEST" ]; then
    resolved="$(resolve_path "$DEST")"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $DEST is a symlink into this repo ($resolved)." >&2
        echo "Remove it (rm \"$DEST\") and re-run; the script will create a real directory." >&2
        exit 1
        ;;
    esac
  fi

  if [ "$UNLINK" -eq 1 ]; then
    if [ ! -d "$DEST" ]; then
      continue
    fi
    for i in "${!names[@]}"; do
      name="${names[$i]}"
      target="$DEST/$name"
      if [ -L "$target" ]; then
        resolved="$(resolve_path "$target")"
        case "$resolved" in
          "$REPO/skills/"*)
            if [ "$DRY_RUN" -eq 1 ]; then
              echo "[dry-run] unlink $target -> $resolved"
            else
              rm "$target"
              echo "unlinked $name ($DEST)"
            fi
            ;;
          *)
            echo "skip $target (symlink points outside this repo: $resolved)"
            ;;
        esac
      fi
    done
    continue
  fi

  if [ "$DRY_RUN" -eq 0 ]; then
    mkdir -p "$DEST"
  fi

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ -L "$target" ]; then
      resolved="$(resolve_path "$target")"
      case "$resolved" in
        "$REPO/skills/"*)
          ;;
        *)
          if [ "$FORCE" -ne 1 ]; then
            echo "warning: skip $target (existing symlink points outside hstack: $resolved; pass --force to overwrite)" >&2
            continue
          fi
          ;;
      esac
    elif [ -e "$target" ]; then
      if [ "$FORCE" -ne 1 ]; then
        echo "warning: skip $target (existing non-symlink file or directory; pass --force to overwrite)" >&2
        continue
      fi
    fi

    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] link $target -> $src"
    else
      if [ -e "$target" ] && [ ! -L "$target" ]; then
        rm -rf "$target"
      fi
      ln -sfn "$src" "$target"
      echo "linked $name -> $src ($DEST)"
    fi
  done
done
