#!/usr/bin/env bash
# Read-only checks: deploy accounts, APIs, leftover secrets and workflows of the repo.
# Writes nothing: provider and accounts go inline in the workflows, no GCP secret.
set -euo pipefail

TARGET="${1:-}"
PROJECT_ID="${2:-}"
REPO="${3:-}"

usage() {
  echo "Usage: $0 <hosting|cloudrun|both> <PROJECT_ID> <owner/repo>" >&2
  echo "Example: $0 both panini-nano-banana techtown-fr/panini-nano-banana" >&2
  exit 1
}

[[ -z "$TARGET" || -z "$PROJECT_ID" || -z "$REPO" ]] && usage
case "$TARGET" in hosting|cloudrun|both) ;; *) echo "ERROR: target must be hosting, cloudrun or both (got: $TARGET)" >&2; usage ;; esac
[[ "$REPO" != */* ]] && { echo "ERROR: repo must be 'owner/name' (got: $REPO)" >&2; exit 1; }

SAS=()
APIS=()
if [[ "$TARGET" == "hosting" || "$TARGET" == "both" ]]; then
  SAS+=("github-actions@${PROJECT_ID}.iam.gserviceaccount.com")
  APIS+=(firebase.googleapis.com firebasehosting.googleapis.com)
fi
if [[ "$TARGET" == "cloudrun" || "$TARGET" == "both" ]]; then
  SAS+=("github-actions-main@${PROJECT_ID}.iam.gserviceaccount.com")
  APIS+=(run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com)
fi

echo "==> Target      : $TARGET"
echo "==> GCP project : $PROJECT_ID"
echo "==> GitHub repo : $REPO"
echo

# --- 1. Deploy accounts (read only) -------------------------------------------
echo "==> [1/4] Deploy service accounts (managed by techtown-infra) ..."
missing_sa=0
for SA in "${SAS[@]}"; do
  if gcloud iam service-accounts describe "$SA" --project="$PROJECT_ID" >/dev/null 2>&1; then
    echo "    ok       $SA"
  else
    echo "    MISSING  $SA (or no read access)"
    missing_sa=1
  fi
done
if [[ $missing_sa -eq 1 ]]; then
  echo "    -> Declare the project in techtown-fr/techtown-infra terraform.tfvars,"
  echo "       merge, then have an owner run terraform-apply.yml. Until then the"
  echo "       deploy jobs fail with 'Gaia id not found for email ...'."
fi

# --- 2. APIs (read only) ------------------------------------------------------
echo "==> [2/4] APIs on $PROJECT_ID ..."
if ENABLED="$(gcloud services list --enabled --project="$PROJECT_ID" --format='value(config.name)' 2>/dev/null)"; then
  MISSING_APIS=()
  for API in "${APIS[@]}"; do
    if grep -qx "$API" <<<"$ENABLED"; then
      echo "    ok       $API"
    else
      echo "    MISSING  $API"
      MISSING_APIS+=("$API")
    fi
  done
  if [[ ${#MISSING_APIS[@]} -gt 0 ]]; then
    echo "    -> A project owner runs once, then records it in techtown-infra MANUAL_ACTIONS.md:"
    echo "       gcloud services enable ${MISSING_APIS[*]} --project $PROJECT_ID"
  fi
else
  echo "    (cannot list services on $PROJECT_ID: check manually)"
fi

# --- 3. Leftover secrets (reported, never deleted) ----------------------------
echo "==> [3/4] Leftover secrets on $REPO ..."
SECRETS="$(gh secret list -R "$REPO" --json name --jq '.[].name' 2>/dev/null)" || SECRETS=""
leftover=0
for NAME in GCP_SERVICE_ACCOUNT GCP_WORKLOAD_IDENTITY_PROVIDER WIF_PROVIDER DEPLOY_SA; do
  if grep -qx "$NAME" <<<"$SECRETS"; then
    echo "    old      $NAME: old convention, delete it once no workflow reads it"
    leftover=1
  fi
done
[[ $leftover -eq 0 ]] && echo "    none"

# --- 4. Workflows of $REPO (read on GitHub, not in the current directory) -----
echo "==> [4/4] Workflows of $REPO ..."
# gh api exits non-zero on 404 (no workflows yet): then there is nothing to check.
WORKFLOWS="$(gh api "repos/$REPO/contents/.github/workflows" --jq '.[] | select(.type == "file") | .path' 2>/dev/null)" || WORKFLOWS=""
for WF in $WORKFLOWS; do
  CONTENT="$(gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/$WF" 2>/dev/null)" || continue
  if grep -qE 'techready-deploy|secrets\.GCP_SERVICE_ACCOUNT' <<<"$CONTENT"; then
    echo "    BROKEN   $WF uses the retired techready-deploy account: migrate it."
  elif grep -qE 'secrets\.(GCP_WORKLOAD_IDENTITY_PROVIDER|WIF_PROVIDER|DEPLOY_SA)|vars\.GCP_WIF_PROVIDER' <<<"$CONTENT"; then
    echo "    migrate  $WF reads the provider or account from a secret/variable: write them inline."
  fi
done

echo
echo "Done. Workflows: templates/deploy-firebase.yml (Hosting) and/or templates/deploy-cloudrun.yml."
