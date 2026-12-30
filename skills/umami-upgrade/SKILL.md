---
name: umami-upgrade
description: >-
  Upgrade TechTown self-hosted Umami through Terraform: deploy the pinned image
  to the IAP console and public login-disabled ingest, update Firebase Hosting
  routes, and validate tracking. Use for Umami upgrades, redeploys, IAP,
  Firebase CDN, or techtown-umami infrastructure changes.
compatibility: Requires Terraform >=1.9, gcloud ADC, and access to techtown-umami and the Umami password secret in techtown-db.
metadata:
  author: techtown
  project: techtown-umami
---

# Upgrade TechTown Umami

Work in a checkout of `techtown-fr/techtown-umami`. Read `AGENTS.md`,
`README.md`, and `terraform/README.md` before changing infrastructure.

## Fixed architecture

```text
Firebase Hosting analytics.techtown.fr /script.js + /api/send
  -> umami-ingest (europe-west9, public Nginx allowlist + Umami sidecar)
Console users -> https://umami.techtown.fr (europe-west1, IAP domain:techtown.fr)
Website provisioning -> signed JWT from keyless umami-website-provisioner
Both -> Cloud SQL techtown-db:europe-west9:techtown-db-prod / umami
```

There is no third Cloud Run tracker proxy or copied `script.js`.

## Upgrade workflow

1. Check the latest stable Umami release and choose a tested, pinned image.
2. Review the Dependabot PR for `terraform/Dockerfile.umami`, or update its
   single `FROM` tag manually.
3. Review and apply:

```bash
terraform -chdir=terraform init
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

4. Run the validation below and confirm a real pageview.

`terraform/Dockerfile.umami` is a dependency manifest only. Terraform reads
its pinned `FROM` image for both Cloud Run services; never build or deploy the
Dockerfile. Use `-var=umami_image=docker.io/umamisoftware/umami:X.Y.Z` only for
a pinned one-off override.

Firebase routes/releases are part of Terraform; do not run `firebase deploy`
for routine upgrades.

The Firebase custom-domain association for `analytics.techtown.fr` is also
Terraform-managed. DNS records are configured manually at GoDaddy. After
creating or changing the association, read
`terraform output firebase_custom_domain_dns_updates`, update GoDaddy, and
apply again to refresh the domain and certificate state.

## Database boundary

The `techtown-db` Terraform project owns the DB, user, password, Cloud SQL IAM, and
cross-project password access. This repo owns the derived
`umami-database-url`.

If the DB password is rotated:

1. apply `techtown-db`;
2. immediately apply `techtown-umami`;
3. verify both Cloud Run revisions.

Never create or rotate the PostgreSQL user from this repo.

## Hard rules

- Never make the `umami` console public or disable IAP.
- Keep the console in `europe-west1` and ingest in `europe-west9`. Do not add
  an Application Load Balancer or serverless NEG.
- Keep `umami-website-provisioner` keyless, restricted to IAP access, and
  signable only by the configured TechTown group.
- `umami-ingest` must keep the Nginx exact path/method allowlist and
  `DISABLE_LOGIN=1` on the internal Umami container. Keep ingest
  `min_instance_count = 1` on both service and revision `scaling` blocks;
  the console may stay at 0.
- Public ingest uses `invoker_iam_disabled = true`; org policy rejects
  `allUsers` IAM grants.
- Firebase may rewrite only `/script.js` and `/api/send`.
- Never replace the Dependabot-tracked `terraform/Dockerfile.umami` with a
  floating tag or use it to build another image.
- Never restore `umami-tracker`, copied `public/script.js`, or imperative
  Cloud Run deploy scripts.
- Never delete the `umami` database during Cloud Run cleanup.
- Do not expose Terraform plans/state because state contains credentials.

## Validation

```bash
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -detailed-exitcode

curl --fail --show-error \
  "https://techtown-umami.web.app/script.js" >/dev/null
curl --fail --show-error \
  "https://analytics.techtown.fr/script.js" >/dev/null
curl --fail --show-error -X OPTIONS \
  "https://analytics.techtown.fr/api/send" >/dev/null
test "$(curl -s -o /dev/null -w '%{http_code}' -X POST \
  "https://analytics.techtown.fr/api/send" \
  -H 'Content-Type: application/json' -d '{}')" = "400"
test "$(curl -s -o /dev/null -w '%{http_code}' \
  "https://analytics.techtown.fr/settings/profile")" = "404"
test "$(curl -s -o /dev/null -w '%{http_code}' \
  "$(terraform -chdir=terraform output -raw ingest_url)/login")" = "404"
test "$(curl -s -o /dev/null -w '%{http_code}' -X POST \
  "$(terraform -chdir=terraform output -raw ingest_url)/api/auth/login" \
  -H 'Content-Type: application/json' -d '{}')" = "404"
```

The empty collect request must reach Umami and return 400, never an IAM/IAP
401/403.
