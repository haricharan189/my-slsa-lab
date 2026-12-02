#!/usr/bin/env bash
# Create YOUR public GitHub repo from the lab files already on this Linux box, then push.
# No GitHub "template repository" required — that path was fragile for training.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/_lib.sh"

# Fallback in case _lib.sh doesn't define die()
if ! declare -F die >/dev/null; then
  die() { warn "$*"; exit 1; }
fi

require_cmd gh git

REPO_NAME="${1:-my-slsa-lab}"
cd "${LAB_ROOT}"

# ---------------------------------------------------------------------------
# GitHub login — must include the 'workflow' scope, otherwise GitHub rejects
# pushes that create/update .github/workflows/*.yml
# ---------------------------------------------------------------------------
info "Checking GitHub login..."
if ! gh auth status -h github.com >/dev/null 2>&1; then
  warn "Not logged in — starting gh auth login (HTTPS, with 'workflow' scope)."
  gh auth login -h github.com -p https -w -s workflow \
    || gh auth login -h github.com -p https -s workflow
fi

has_workflow_scope() {
  gh api -i user 2>/dev/null \
    | tr -d '\r' \
    | grep -i '^x-oauth-scopes:' \
    | grep -qw 'workflow'
}

if ! has_workflow_scope; then
  if [[ -n "${GH_TOKEN:-}${GITHUB_TOKEN:-}" ]]; then
    die "GH_TOKEN/GITHUB_TOKEN is set but lacks the 'workflow' scope. Use a token with 'repo' + 'workflow', or unset it and re-run."
  fi
  warn "Your gh token lacks the 'workflow' scope — refreshing (approve in the browser)..."
  gh auth refresh -h github.com -s workflow
  has_workflow_scope || die "Token still has no 'workflow' scope; cannot push workflow files."
  ok "Token now has 'workflow' scope"
fi

OWNER="$(gh api user -q .login)"
TARGET="${OWNER}/${REPO_NAME}"
ok "Logged in as ${OWNER}"

# Make git use gh's (scoped) token for HTTPS pushes
gh auth setup-git || die "gh auth setup-git failed; git may fall back to an old credential."

# ---------------------------------------------------------------------------
# Local git repo + origin remote
# ---------------------------------------------------------------------------
if [[ -d .git ]] && git remote get-url origin >/dev/null 2>&1; then
  CURRENT="$(git remote get-url origin)"
  if normalize_repo "${CURRENT}" | grep -qx "${TARGET}"; then
    info "origin already points at ${TARGET}"
    # Force HTTPS so gh's credential helper is used (not an SSH key / old token)
    git remote set-url origin "https://github.com/${TARGET}.git"
  else
    warn "Replacing origin (${CURRENT}) → https://github.com/${TARGET}.git"
    git remote remove origin 2>/dev/null || true
    git remote add origin "https://github.com/${TARGET}.git"
  fi
else
  if [[ ! -d .git ]]; then
    git init -b main
    ok "Initialized git repo (main)"
  fi
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/${TARGET}.git"
fi

# Ensure there is at least one commit to push
if ! git rev-parse HEAD >/dev/null 2>&1; then
  git add -A
  git -c user.email="${OWNER}@users.noreply.github.com" -c user.name="${OWNER}" \
    commit -m "SLSA lab starting point" || true
fi

# ---------------------------------------------------------------------------
# Create the GitHub repo if needed (empty remote), then push local files
# ---------------------------------------------------------------------------
if gh repo view "${TARGET}" >/dev/null 2>&1; then
  warn "GitHub repo ${TARGET} already exists — pushing local lab files to it."
else
  info "Creating public repo ${TARGET}..."
  gh repo create "${TARGET}" --public --description "SLSA Provenance Lab (learner copy)"
  ok "Created ${TARGET}"
fi

git branch -M main
info "Pushing to origin/main..."
if ! git push -u origin main; then
  die "Push failed. If the error mentions 'workflow' scope, run:
    gh auth refresh -h github.com -s workflow && gh auth setup-git
  then re-run this script."
fi

export LEARNER_REPO="${TARGET}"
ok "Bootstrap complete"
echo
echo "=============================================="
echo "  Repo:  https://github.com/${TARGET}"
echo "  Next:  follow LAB_QUICKSTART.md  (or LAB_DETAILED.md)"
echo "  First: ./scripts/release.sh v1.0.0"
echo "=============================================="
echo
echo "Tip: keep working in this directory (${LAB_ROOT})."
echo "     Builds run on GitHub Actions; you verify here with gh."