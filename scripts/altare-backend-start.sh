#!/bin/sh
# Altare start command for the DeepTutor backend (Python 3.12).
# Runs from the repository root. Safe to run on every boot:
# - `deeptutor init --non-interactive` creates missing settings and
#   preserves saved settings.
# - `deeptutor config apply` runs ONLY when the EXAONE profile is not
#   already present. Re-applying would write api_key "" and wipe a key
#   the user pasted in Settings, so it must stay gated behind this check.
# - `deeptutor serve` binds 0.0.0.0:$PORT (host default is 0.0.0.0).
# The API key is NEVER in this repo or in env vars: the user pastes it
# in the deployed app's Settings UI after the first deploy (and again
# after any redeploy, because Altare does not carry runtime-written
# settings files across deploys).
set -e
cd "$(dirname "$0")/.."
export DEEPTUTOR_HOME="$PWD"
command -v deeptutor >/dev/null 2>&1 || export PATH="$PWD/.venv/bin:$PATH"
deeptutor init --non-interactive
if ! grep -q "k-exaone_v2.5" data/user/settings/model_catalog.json 2>/dev/null; then
  deeptutor config apply altare/setup-exaone.json || echo "WARNING: EXAONE profile apply failed; set provider/model/base URL in Settings UI."
fi
exec deeptutor serve --port "$PORT"
