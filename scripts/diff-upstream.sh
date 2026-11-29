#!/usr/bin/env bash
set -euo pipefail

# Shows what changed in the upstream skill repositories since the commits
# recorded in upstream.json, so hstack skills can be checked for drift.
#
# Usage:
#   ./scripts/diff-upstream.sh [--fetch] [--name-status | --patch] [--source <id>]

REPO="$(cd "$(dirname "$0")/.." && pwd)"
UPSTREAM="$REPO/upstream.json"

MODE="--stat"
FETCH=0
ONLY=""

usage() {
  cat <<'EOF'
Usage: ./scripts/diff-upstream.sh [OPTIONS]

Options:
  --fetch             Run `git fetch origin <ref>` in each clone first, then
                      compare against origin/<ref> instead of the local HEAD
  --name-status       List changed files instead of a diffstat
  --patch             Print the full diff
  --source <id>       Only check one source from upstream.json
  -h, --help          Show this help message
EOF
}

expand_tilde() {
  local p="$1"
  case "$p" in
    "~")
      printf '%s\n' "$HOME"
      ;;
    "~/"*)
      printf '%s\n' "$HOME/${p:2}"
      ;;
    *)
      printf '%s\n' "$p"
      ;;
  esac
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --fetch)
      FETCH=1
      ;;
    --name-status)
      MODE="--name-status"
      ;;
    --patch)
      MODE="--patch"
      ;;
    --source)
      if [ "$#" -lt 2 ]; then
        echo "error: --source requires an id" >&2
        usage >&2
        exit 1
      fi
      ONLY="$2"
      shift
      ;;
    --source=*)
      ONLY="${1#--source=}"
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

if [ ! -f "$UPSTREAM" ]; then
  echo "error: missing $UPSTREAM" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "error: python3 is required to read upstream.json" >&2
  exit 1
fi

MAP_PY="$(cat <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

reverse = {}
for skill, sources in data.get("adaptedFrom", {}).items():
    for source in sources:
        reverse.setdefault(source, []).append(skill)

touched = set()
for line in sys.stdin.read().splitlines():
    parts = line.split("/")
    if len(parts) >= 4 and parts[0] == "pstack" and parts[1] == "skills":
        touched.add(parts[2])

for name in sorted(touched):
    hits = reverse.get(name)
    if hits:
        print("   affects hstack: " + ", ".join("/" + hit for hit in hits))
    else:
        print("   no hstack skill maps to pstack/" + name)
PY
)"

errors=0
checked=0
changed=0

while IFS=$'\t' read -r id repo clone ref commit paths; do
  [ -n "$id" ] || continue
  if [ -n "$ONLY" ] && [ "$ONLY" != "$id" ]; then
    continue
  fi

  dir="$(expand_tilde "$clone")"
  short_commit="$(printf '%s' "$commit" | cut -c1-7)"
  checked=$((checked + 1))

  echo "== $repo @ $ref $short_commit"

  if [ ! -d "$dir" ] || ! git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
    echo "   error: no git clone at $dir" >&2
    echo "   clone it first: git clone https://github.com/$repo \"$dir\"" >&2
    errors=$((errors + 1))
    echo
    continue
  fi

  if ! git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null; then
    echo "   error: commit $commit is not in this clone (fetch or re-clone)" >&2
    errors=$((errors + 1))
    echo
    continue
  fi

  target="HEAD"
  target_label="HEAD (local clone)"
  if [ "$FETCH" -eq 1 ]; then
    if git -C "$dir" fetch --quiet --prune origin "$ref" 2>/dev/null; then
      if git -C "$dir" rev-parse --verify --quiet "origin/$ref^{commit}" >/dev/null; then
        target="origin/$ref"
        target_label="origin/$ref (fetched)"
      fi
    else
      echo "   warning: git fetch failed; comparing against the local HEAD" >&2
    fi
  fi

  echo "   https://github.com/$repo (clone: $dir)"
  echo "   scope: $paths"
  echo "   comparing $short_commit..$target_label"

  if [ -n "$(git -C "$dir" status --porcelain 2>/dev/null)" ]; then
    echo "   note: local clone has uncommitted changes; the diff uses committed trees only"
  fi

  IFS='|' read -r -a scope <<< "$paths"

  if [ "$MODE" = "--patch" ]; then
    diff_out="$(git -C "$dir" diff "$commit..$target" -- "${scope[@]}")"
  else
    diff_out="$(git -C "$dir" diff "$MODE" "$commit..$target" -- "${scope[@]}")"
  fi

  if [ -z "$diff_out" ]; then
    echo "   no changes"
    echo
    continue
  fi

  changed=$((changed + 1))
  printf '%s\n' "$diff_out" | sed 's/^/   /'

  changed_files="$(git -C "$dir" diff --name-only "$commit..$target" -- "${scope[@]}")"
  if [ -n "$changed_files" ]; then
    printf '%s\n' "$changed_files" | python3 -c "$MAP_PY" "$UPSTREAM"
  fi

  echo
done < <(python3 - "$UPSTREAM" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

for source in data["sources"]:
    fields = [
        source["id"],
        source["repo"],
        source["clone"],
        source["ref"],
        source["commit"],
        "|".join(source["paths"]),
    ]
    print("\t".join(fields))
PY
)

if [ "$checked" -eq 0 ]; then
  echo "error: no source matched ${ONLY:-any}" >&2
  exit 1
fi

if [ "$changed" -gt 0 ]; then
  echo "Review the changes above, then update commit, commitDate, and syncedAt in upstream.json"
  echo "in the same commit as any hstack skill change."
fi

if [ "$errors" -gt 0 ]; then
  exit 1
fi
