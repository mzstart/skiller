#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${REPO_DIR}/skills"

TARGETS=(
  "${HOME}/.agents/skills"
  "${HOME}/.claude/skills"
  "${HOME}/.gemini/config/skills"
)

WITH_GEMINI_CLI=false
UNINSTALL=false

for arg in "$@"; do
  case "$arg" in
    --gemini-cli)
      WITH_GEMINI_CLI=true
      ;;
    --uninstall)
      UNINSTALL=true
      ;;
    -h|--help)
      echo "Usage: $0 [--gemini-cli] [--uninstall]"
      echo "  --gemini-cli  Also symlink skills into ~/.gemini/skills"
      echo "  --uninstall   Remove skiller* symlinks from target directories"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ "$WITH_GEMINI_CLI" == true ]] || [[ -d "${HOME}/.gemini/skills" ]]; then
  TARGETS+=("${HOME}/.gemini/skills")
fi

for target in "${TARGETS[@]}"; do
  if [[ "$UNINSTALL" == true ]]; then
    if [[ -d "$target" ]]; then
      for skill_path in "${SKILLS_DIR}"/skiller*; do
        skill_name="$(basename "$skill_path")"
        dest="${target}/${skill_name}"
        if [[ -L "$dest" ]]; then
          rm -f "$dest"
          echo "Removed symlink: ${dest}"
        fi
      done
    fi
    continue
  fi

  mkdir -p "$target"
  for skill_path in "${SKILLS_DIR}"/skiller*; do
    [[ -d "$skill_path" ]] || continue
    skill_name="$(basename "$skill_path")"
    dest="${target}/${skill_name}"
    if [[ -e "$dest" && ! -L "$dest" ]]; then
      echo "WARNING: Skipping ${dest} (exists and is not a symlink)" >&2
      continue
    fi
    ln -sfn "$skill_path" "$dest"
    echo "Linked: ${dest} -> ${skill_path}"
  done
done

echo "Done."
