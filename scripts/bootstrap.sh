#!/usr/bin/env bash
# Run once in the development sandbox after creating a repo from this template.
set -euo pipefail

BMAD_VERSION="6.12.4"
# TEA is installed from its own repo; without a pin the installer picks whatever tag it resolves on the day.
TEA_TAG="v1.27.2"

for tool in node npx python3 uv git; do
  command -v "$tool" >/dev/null || { echo "bootstrap: '$tool' is required" >&2; exit 1; }
done

repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

# The sandbox runs the product's tests locally, so its Node must be the product's line.
scripts/toolchain-check.sh --sandbox

npx --yes "bmad-method@${BMAD_VERSION}" install \
  --yes \
  --directory "$repo_root" \
  --modules bmm,tea \
  --tools claude-code \
  --pin "tea=${TEA_TAG}" \
  --user-name "$(git config user.name || echo Owner)"

# BMAD silently falls back to defaults when uv cannot resolve overrides; fail loudly instead.
uv run _bmad/scripts/resolve_customization.py --skill .claude/skills/bmad-prd \
  --project-root . --key workflow | grep -q 'docs/standards/planning.md' \
  || { echo "bootstrap: BMAD overrides in _bmad/custom/ are not being applied" >&2; exit 1; }

echo "Bootstrap done. Commit _bmad/ and .claude/skills/ on a branch and open a PR for the owner to merge."
