---
name: umami-create-website
description: >-
  Create or reuse a website in TechTown's self-hosted Umami, retrieve its
  website ID, validate public collection, and generate the tracking script.
  Use when adding an Umami website, requesting a websiteId, or injecting the
  TechTown analytics tracker.
compatibility: Requires Bash, curl, jq, gcloud ADC, IAP access, and Secret Manager access in techtown-umami.
metadata:
  author: techtown
  project: techtown-umami
---

# Create a TechTown Umami website

Work in a checkout of `techtown-fr/techtown-umami`. Read `AGENTS.md` before
running the workflow. The create script ships with this skill.

## Architecture

- Admin dashboard: `https://umami.techtown.fr`.
- Admin API default (IAP JWT audience):
  `https://umami-r7ffqg3tba-ew.a.run.app/websites`.
- Public tracking origin: `https://analytics.techtown.fr`.
- Public ingest exposes only `/script.js` and `/api/send`; it cannot create a
  website.

If the current `run.app` URL changes, retrieve it for an override with:

```bash
terraform -chdir=terraform output -raw console_url
```

Do not make the provisioning script call Terraform.

## Prerequisites

The scripts verify ADC and run `gcloud auth login --update-adc` interactively
when ADC is missing or expired.

Terraform must first create
`umami-website-provisioner@techtown-umami.iam.gserviceaccount.com`. Members of
the `techtown.fr` domain may sign a short-lived JWT as that identity. The scripts
use `gcloud iam service-accounts sign-jwt` and impersonate the same identity
to read only `umami-admin-password`; there is no OAuth client or service
account key file.

## Workflow

1. Create or reuse the website:

Run the commands from the `techtown-umami` repository root. Point
`CREATE_WEBSITE` at this skill's `scripts/create-website.sh`.

```bash
WEBSITE_ID="$(
  bash "$CREATE_WEBSITE" \
    --name "Site name" \
    --domain "example.com" \
    --print-id-only
)"
```

Override the console after a Cloud Run URL change:

```bash
UMAMI_CONSOLE_URL="https://new-url.run.app/websites" \
  bash "$CREATE_WEBSITE" \
  --name "Site name" \
  --domain "example.com"
```

2. Validate the admin record and public collection:

```bash
./test/test-add-website.sh --website-id "${WEBSITE_ID}"
```

The test sends one synthetic pageview to
`/__umami_provisioning_test__`, then verifies that public admin routes remain
blocked.

3. Return the website ID and this snippet:

```html
<script
  defer
  src="https://analytics.techtown.fr/script.js"
  data-website-id="WEBSITE_ID"></script>
```

## Hard rules

- Never call `analytics.techtown.fr` or `umami-ingest` for admin operations.
- Never print the admin password or auth tokens.
- Never create or download a service account key.
- Never create websites directly in PostgreSQL.
- Do not change Terraform, IAP, Cloud Run, or DNS as part of website creation.
- Do not proceed past a failed validation.
