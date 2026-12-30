#!/usr/bin/env bash
set -euo pipefail

APP_PROJECT_ID="${APP_PROJECT_ID:-techtown-umami}"
TRACKING_ORIGIN="${TRACKING_ORIGIN:-https://analytics.techtown.fr}"
UMAMI_PROVISIONER_SERVICE_ACCOUNT="${UMAMI_PROVISIONER_SERVICE_ACCOUNT:-umami-website-provisioner@techtown-umami.iam.gserviceaccount.com}"

# Default console URL (UI path /websites kept for readability).
# If this run.app URL changes after a recreate, refresh it with:
#   terraform -chdir=terraform output -raw console_url
# Dashboard hostname: https://umami.techtown.fr
: "${UMAMI_CONSOLE_URL:=https://umami-r7ffqg3tba-ew.a.run.app/websites}"

name=""
domain=""
print_id_only=false
work_dir=""
admin_password=""
iap_token=""
umami_token=""

usage() {
  cat <<'EOF'
Usage:
  create-website.sh --name NAME --domain DOMAIN [--print-id-only]

Creates an Umami website through the IAP-protected admin API. If DOMAIN
already exists, its website ID is reused.

Environment:
  UMAMI_CONSOLE_URL    Admin URL (defaults to the current run.app /websites URL)
  UMAMI_PROVISIONER_SERVICE_ACCOUNT
                       Service account that signs the short-lived IAP JWT
  APP_PROJECT_ID       GCP project (default: techtown-umami)
  TRACKING_ORIGIN      Public tracker origin (default: analytics.techtown.fr)
EOF
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

cleanup() {
  unset admin_password iap_token umami_token
  if [[ -n "${work_dir}" ]]; then
    rm -rf "${work_dir}"
  fi
}
trap cleanup EXIT

while [[ $# -gt 0 ]]; do
  case "$1" in
    --name)
      [[ $# -ge 2 ]] || die "--name requires a value"
      name="$2"
      shift 2
      ;;
    --domain)
      [[ $# -ge 2 ]] || die "--domain requires a value"
      domain="$2"
      shift 2
      ;;
    --print-id-only)
      print_id_only=true
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      die "unknown argument: $1"
      ;;
  esac
done

[[ -n "${name}" ]] || die "--name is required"
[[ -n "${domain}" ]] || die "--domain is required"
[[ "${domain}" != *"://"* && "${domain}" != */* ]] ||
  die "--domain must be a hostname without scheme or path"
[[ "${UMAMI_CONSOLE_URL}" =~ ^https://[^/]+(/.*)?$ ]] ||
  die "UMAMI_CONSOLE_URL must be an HTTPS URL"

for command in curl gcloud jq; do
  command -v "${command}" >/dev/null 2>&1 ||
    die "missing required command: ${command}"
done

ensure_adc() {
  if gcloud auth application-default print-access-token >/dev/null 2>&1 &&
    gcloud auth print-access-token >/dev/null 2>&1; then
    return
  fi

  printf 'gcloud credentials or ADC are missing or expired; opening login.\n' >&2
  gcloud auth login --update-adc ||
    die "gcloud auth login --update-adc failed"
  gcloud auth application-default print-access-token >/dev/null 2>&1 ||
    die "Application Default Credentials are still unavailable after login"
  gcloud auth print-access-token >/dev/null 2>&1 ||
    die "active gcloud user credentials are still unavailable after login"
}

api_request() {
  local method="$1"
  local path="$2"
  local authorization="${3:-}"
  local data="${4:-}"
  local -a args=(
    --silent
    --show-error
    --output "${work_dir}/response.json"
    --write-out '%{http_code}'
    --request "${method}"
    --header "Proxy-Authorization: Bearer ${iap_token}"
    --header 'Accept: application/json'
  )

  if [[ -n "${authorization}" ]]; then
    args+=(--header "Authorization: Bearer ${authorization}")
  fi
  if [[ -n "${data}" ]]; then
    args+=(--header 'Content-Type: application/json' --data "${data}")
  fi

  API_STATUS="$(curl "${args[@]}" "${console_origin}${path}")"
  API_BODY="$(<"${work_dir}/response.json")"
}

assert_api_success() {
  local operation="$1"
  if [[ "${API_STATUS}" =~ ^2[0-9][0-9]$ ]]; then
    return
  fi

  local message
  message="$(jq -r '.error.message // .message // empty' <<<"${API_BODY}" 2>/dev/null || true)"
  if [[ -n "${message}" ]]; then
    die "${operation} failed (HTTP ${API_STATUS}): ${message}"
  fi
  die "${operation} failed (HTTP ${API_STATUS})"
}

ensure_adc
work_dir="$(mktemp -d)"

console_host="${UMAMI_CONSOLE_URL#https://}"
console_origin="https://${console_host%%/*}"

issued_at="$(date +%s)"
expires_at="$((issued_at + 3600))"
jq -cn \
  --arg identity "${UMAMI_PROVISIONER_SERVICE_ACCOUNT}" \
  --arg audience "${console_origin}/*" \
  --argjson issued_at "${issued_at}" \
  --argjson expires_at "${expires_at}" \
  '{
    iss: $identity,
    sub: $identity,
    aud: $audience,
    iat: $issued_at,
    exp: $expires_at
  }' >"${work_dir}/iap-claim.json"

gcloud iam service-accounts sign-jwt \
  --iam-account="${UMAMI_PROVISIONER_SERVICE_ACCOUNT}" \
  "${work_dir}/iap-claim.json" \
  "${work_dir}/iap-token.jwt" >/dev/null 2>&1 ||
  die "could not sign the IAP JWT; apply Terraform and use a techtown.fr account"
iap_token="$(<"${work_dir}/iap-token.jwt")"
[[ -n "${iap_token}" ]] || die "gcloud returned an empty signed IAP JWT"

admin_password="$(
  gcloud secrets versions access latest \
    --secret=umami-admin-password \
    --project="${APP_PROJECT_ID}" \
    --impersonate-service-account="${UMAMI_PROVISIONER_SERVICE_ACCOUNT}"
)" || die "could not read the Umami admin password from Secret Manager"
[[ -n "${admin_password}" ]] || die "the Umami admin password secret is empty"

login_payload="$(jq -cn --arg password "${admin_password}" \
  '{username: "admin", password: $password}')"
api_request POST "/api/auth/login" "" "${login_payload}"
assert_api_success "Umami login"

umami_token="$(jq -r '.token // .data.token // empty' <<<"${API_BODY}")"
[[ -n "${umami_token}" ]] || die "Umami login response did not contain a token"
unset admin_password login_payload

api_request GET "/api/websites" "${umami_token}"
assert_api_success "website lookup"

website_id="$(
  jq -r --arg domain "${domain}" '
    (.data // .) |
    if type == "array" then . else [] end |
    map(select(.domain == $domain)) |
    .[0].id // empty
  ' <<<"${API_BODY}"
)"

if [[ -n "${website_id}" ]]; then
  printf 'Website already exists for %s; reusing it.\n' "${domain}" >&2
else
  create_payload="$(jq -cn \
    --arg name "${name}" \
    --arg domain "${domain}" \
    '{name: $name, domain: $domain}')"
  api_request POST "/api/websites" "${umami_token}" "${create_payload}"
  assert_api_success "website creation"
  website_id="$(jq -r '.id // .data.id // empty' <<<"${API_BODY}")"
  [[ -n "${website_id}" ]] ||
    die "website creation response did not contain an ID"
fi

if [[ "${print_id_only}" == "true" ]]; then
  printf '%s\n' "${website_id}"
  exit 0
fi

cat <<EOF
website_id=${website_id}
tracking_origin=${TRACKING_ORIGIN}

<script
  defer
  src="${TRACKING_ORIGIN}/script.js"
  data-website-id="${website_id}"></script>
EOF
