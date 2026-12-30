---
name: gcp-wif-cicd
description: >-
  Set up keyless GitHub Actions deploys (Firebase Hosting, Cloud Run) for a
  techtown-fr repo through Workload Identity Federation, with the per-project
  github-actions@ / github-actions-main@ accounts declared in
  techtown-infra terraform.tfvars. Use when a repo needs CI/CD to Firebase or
  Cloud Run, when a workflow fails with "Gaia id not found" or cannot
  impersonate a deploy account, or when a repo still uses techready-deploy
  or reads the provider or account from a secret (GCP_SERVICE_ACCOUNT,
  GCP_WORKLOAD_IDENTITY_PROVIDER, WIF_PROVIDER). Asks before the Terraform
  apply.
metadata:
  author: techtown
  version: "1.0"
---

# Keyless CI/CD via Workload Identity Federation (Firebase Hosting / Cloud Run)

GitHub Actions authenticates to Google Cloud through the org-wide Workload
Identity pool, then impersonates a **deploy service account that lives in the
target project and is managed in Terraform** by
[`techtown-fr/techtown-infra`](https://github.com/techtown-fr/techtown-infra)
(`modules/github_actions_ci`). No service-account JSON key is ever created.

Two deploy targets, often both in one repo:

- **hosting**: static site to Firebase Hosting (preview channel per PR, live on
  `main`), plus RTDB or Firestore rules when the workflow deploys them.
- **cloudrun**: container to Cloud Run, built from source
  (`gcloud run deploy --source`), from `main` only.

> The agent applies this skill end-to-end: it prepares the techtown-infra
> change (branch + PR) and creates the workflow files in the app repo. No GCP
> secret or variable is set on the repo. The **Terraform apply** is
> owner-gated: the agent never dispatches it on its own, it asks the user.

## Retired: `techready-deploy@iam-workload-identity`

Older repos and older versions of this skill used a shared, hand-made account,
`techready-deploy@iam-workload-identity.iam.gserviceaccount.com`, with a
per-repo `workloadIdentityUser` binding added by `setup-cicd.sh` and a
`GCP_SERVICE_ACCOUNT` secret. **It was retired on 2026-11-13**: its WIF and
role bindings were removed and the account disabled (techtown-infra
`MANUAL_ACTIONS.md`, "Retiring techready-deploy"). Never bind anything to it
again, never set `GCP_SERVICE_ACCOUNT`. A repo still using it fails at the
auth step: migrate it with this skill.

## Constants

| Item | Value |
|------|-------|
| GitHub org | `techtown-fr` (the provider rejects tokens from any other owner) |
| WIF pool project | `iam-workload-identity` (number `690787741524`) |
| WIF provider | `projects/690787741524/locations/global/workloadIdentityPools/github/providers/github` |
| Any-branch deploy SA | `github-actions@<PROJECT_ID>.iam.gserviceaccount.com` |
| Main-only deploy SA | `github-actions-main@<PROJECT_ID>.iam.gserviceaccount.com` |

The provider maps `attribute.repository` (`owner/name`) and
`attribute.repository_ref` (`owner/name@refs/heads/main`). techtown-infra binds:

- `github-actions@<project>` to `attribute.repository/<owner/repo>`: any
  branch and any pull request of **that repo only**. Used for Hosting
  previews and live deploys.
- `github-actions-main@<project>` to
  `attribute.repository_ref/<owner/repo>@refs/heads/main`: only a run on
  `main`. A `pull_request` token carries `refs/pull/N/merge`, so it never
  matches. Used for Cloud Run and for any role that reaches production data
  (`run.admin`, `iam.serviceAccountUser`, `storage.admin`,
  `firebasedatabase.admin`...): those must not reach a PR workflow.

Both accounts get `workloadIdentityUser` + `serviceAccountTokenCreator` for
their principal set, plus the project roles you list. The module also enables
`cloudresourcemanager`, `serviceusage`, `firebase` and `firebasehosting` on the
project, nothing else.

## Rules (each one was a review finding)

- **Any-branch account = PR account.** In `roles` / `github_actions_roles`,
  nothing that reads, writes or controls access to production data: no
  `firebasedatabase.admin`, `firebaserules.admin`, `datastore.*`, `run.admin`,
  `storage.admin`, `iam.serviceAccountUser`, and no
  `serviceusage.apiKeysViewer`. Those go to the main-only account, and the
  workflow step that needs them authenticates as `github-actions-main@`.
- **No IAM binding outside Terraform**, by hand or by script. An API enabled
  by hand is recorded in techtown-infra `MANUAL_ACTIONS.md`.
- **Provider and account inline, no GCP secret.** The provider is the same
  identifier for the whole org and the accounts follow
  `github-actions[-main]@<PROJECT_ID>`: both are written in the workflow. A
  wrong secret would only show up after the merge, since Cloud Run and rules
  jobs only run on `main`. `GCP_SERVICE_ACCOUNT`, `GCP_WORKLOAD_IDENTITY_PROVIDER`,
  `WIF_PROVIDER` / `DEPLOY_SA` and `vars.GCP_WIF_PROVIDER` are old conventions
  to migrate, never to create.
- **Re-read before you cite.** Before writing that an example matches a PR,
  `terraform.tfvars` or a workflow, fetch and read its current version
  (`git show origin/<branch>:<file>`): open PRs keep changing.
- **One procedure, not two.** If you add a secret name, a manual command or a
  step that `MANUAL_ACTIONS.md` (or another doc) already covers, align with it
  or update it in the same PR.
- **Short headers.** Comments at the top of a workflow or script: 3 lines at
  most, only the non-obvious why. No `…` in code: it must stay copy-pasteable.
- **Only what the PR announces.** Unrelated files (a sample `firebase.json`,
  a refactor) go in another PR.

## What to ask the user

- **PROJECT_ID** and **REPO** (`techtown-fr/<name>`).
- **Targets**: Hosting, Cloud Run, or both. For Cloud Run: service name,
  region (default `europe-west1`), source dir.
- What the Hosting job deploys besides the site: RTDB rules, Firestore
  rules/indexes, a `firebase.json` rewrite to a Cloud Run service. Each adds a
  role (table below).
- Whether the project is declared in techtown-infra `folders` (created by
  Terraform) or not. Check, don't guess:
  `git -C <techtown-infra> show origin/main:terraform.tfvars | grep -n '"<PROJECT_ID>"'`.

## Workflow

```
- [ ] Step 1: Declare the accounts in techtown-infra (PR, plan, merge)
- [ ] Step 2: Owner applies techtown-infra (terraform-apply.yml)
- [ ] Step 3: Create the workflow files in the app repo
- [ ] Step 4: Run scripts/setup-cicd.sh (read-only checks)
- [ ] Step 5: Push / open a PR, confirm the deploys
```

Steps 3 and 4 can be done while step 2 waits; the deploy jobs fail with
"Gaia id not found" until the apply has run.

### Step 1: Declare the accounts in techtown-infra

Work from an up-to-date `origin/main` (fresh branch or worktree). Never switch
branches in someone's existing checkout: read with
`git show origin/main:<file>` or create a worktree.

Edit `terraform.tfvars`, in one of two places.

**Project outside `folders`** (created by hand, from the Firebase console,
etc.): add an entry to `external_ci_projects`, keys sorted alphabetically.

```hcl
external_ci_projects = {
  "<PROJECT_ID>" = {
    # Why each non-obvious role is there (run.viewer: rewrite to Cloud Run, ...).
    repo  = "techtown-fr/<repo>"
    roles = ["roles/firebasehosting.admin", "roles/serviceusage.serviceUsageConsumer"]
    # Only if the repo deploys to Cloud Run or RTDB rules (github-actions-main, main branch only).
    main_only_roles = ["roles/artifactregistry.admin", "roles/cloudbuild.builds.editor", "roles/iam.serviceAccountUser", "roles/run.admin", "roles/serviceusage.serviceUsageConsumer", "roles/storage.admin"]
  }
}
```

**Project inside `folders`**: set the fields on the project entry itself.
`github_actions_roles` defaults to `["roles/firebasehosting.admin"]` only:
always set it explicitly.

```hcl
"<PROJECT_ID>" = {
  display_name              = "..."
  github_actions_repo       = "techtown-fr/<repo>"
  github_actions_roles      = ["roles/firebasehosting.admin", "roles/serviceusage.serviceUsageConsumer"]
  github_actions_main_roles = ["roles/artifactregistry.admin", "roles/cloudbuild.builds.editor", "roles/iam.serviceAccountUser", "roles/run.admin", "roles/serviceusage.serviceUsageConsumer", "roles/storage.admin"]
}
```

A repo that also plans/applies its own Terraform from CI goes in
`tfstate_ci_projects` too (see the techtown-infra README); a plain deploy
does not.

#### Reference role sets (from techtown-infra `terraform.tfvars`)

`roles` / `github_actions_roles` (account `github-actions`, any branch, so
nothing here may read or change production data):

| Need | Roles | Seen on |
|------|-------|---------|
| Firebase Hosting (previews + live) | `roles/firebasehosting.admin`, `roles/serviceusage.serviceUsageConsumer` | `panini-nano-banana` |
| `firebase.json` rewrites to a Cloud Run service | add `roles/run.viewer` (Hosting needs `run.services.get` to release that config) | `techready-2026`, `techtown-fr-website`, `panini-nano-banana` |

Leave out `roles/serviceusage.apiKeysViewer`. Older entries (`techready-2027`,
`techtown-training-cursor`...) still grant it, but Hosting and Database deploys
don't read API keys (firebase-tools only does for init, App Hosting and
Crashlytics). On an any-branch account it would let a PR read keys such as an
unrestricted Gemini key (#100).

`main_only_roles` / `github_actions_main_roles` (account `github-actions-main`,
`main` only):

| Need | Roles | Seen on |
|------|-------|---------|
| Cloud Run (`gcloud run deploy --source`) | `roles/artifactregistry.admin`, `roles/cloudbuild.builds.editor`, `roles/iam.serviceAccountUser`, `roles/run.admin`, `roles/serviceusage.serviceUsageConsumer`, `roles/storage.admin` | `techready-2026`, `techtown-fr-website`, `panini-nano-banana` |
| RTDB rules (`firebase deploy --only database`) | add `roles/firebasedatabase.admin`: it also grants read/write on every record | `panini-nano-banana` |
| Firestore rules + indexes | add `roles/firebaserules.admin`, `roles/datastore.indexAdmin`: whoever deploys rules controls data access | (`techtown-training-app` still has them in `roles`) |

With Cloud Run and RTDB rules, that is 7 roles on `github-actions-main`
(`panini-nano-banana`). A repo that only deploys rules, without Cloud Run,
gets just the rules roles in `main_only_roles`. Never move these to `roles`:
a PR workflow would then hold `run.admin` or the production database.

Grant only what the workflow uses. Add a short comment above any role that is
not in the base Hosting set.

#### PR, plan, merge

1. Commit on a branch (`feat/<project>-ci`) and open a PR on
   `techtown-fr/techtown-infra`. Say why (which workflows, which account
   does what) and list the roles.
2. `terraform-plan.yml` runs automatically on the PR and comments the plan.
   Read it: for one project, expect 1 or 2 service accounts, 2 WIF bindings
   per account, one binding per role and the 4 module APIs (already enabled
   APIs change nothing). Anything else in the plan is drift already on `main`
   (merged, not yet applied): say so in the PR, the apply will carry it too.
3. Merge after review (CODEOWNERS).

### Step 2: Owner applies techtown-infra

The apply is never automatic. An org owner listed in `infra_apply_actor_ids`
dispatches **Terraform Apply** (`terraform-apply.yml`) on `main`, typing
`apply` in the confirmation input, after reviewing the latest plan on `main`.
Ask the user to do it, or to explicitly tell you to run it if they are such an
owner:

```bash
gh workflow run terraform-apply.yml -R techtown-fr/techtown-infra --ref main -f confirm=apply
```

Check afterwards:

```bash
gcloud iam service-accounts describe github-actions@<PROJECT_ID>.iam.gserviceaccount.com --project <PROJECT_ID>
gcloud iam service-accounts describe github-actions-main@<PROJECT_ID>.iam.gserviceaccount.com --project <PROJECT_ID>
```

### Step 3: Create the files in the app repo (the agent does this)

- **hosting**: `.github/workflows/deploy-firebase.yml` from
  [templates/deploy-firebase.yml](templates/deploy-firebase.yml). Older repos
  (`techtown-website`, `panini-nano-banana`) call it `deploy.yml`: keep their
  name, don't rename for the sake of it. Replace `<PROJECT_ID>`,
  adapt the build steps and working directory, keep or delete the optional
  rules steps (second auth as `github-actions-main`, push to `main` only).
- **cloudrun**: `.github/workflows/deploy-backend.yml` from
  [templates/deploy-cloudrun.yml](templates/deploy-cloudrun.yml). Set
  `env.SERVICE`, `env.GCP_REGION`, `env.SOURCE_DIR`, the `paths` filters and
  the smoke-test path. The source dir needs a `Dockerfile` (or must be
  buildpack-compatible).
- Both in one repo: keep the `paths-ignore` / `paths` filters so a front-only
  push does not redeploy the API, and the reverse.

Template rules worth keeping:

- `service_account` is the literal
  `github-actions@<PROJECT_ID>.iam.gserviceaccount.com` (Hosting) or
  `github-actions-main@${{ env.GCP_PROJECT_ID }}.iam.gserviceaccount.com`
  (Cloud Run, `GCP_PROJECT_ID` set in the workflow `env`) and
  `github-actions-main@<PROJECT_ID>.iam.gserviceaccount.com` (rules), next to
  the inline `workload_identity_provider`. Never a secret or a repo variable.
- In the Hosting workflow, the `github-actions-main` auth step sets
  `export_environment_variables: false`, so the Hosting steps keep the
  `github-actions` credentials.
- Always set `project_id` on `google-github-actions/auth`, so gcloud and
  firebase-tools never fall back to another project.
- Cloud Run: PRs only run a `validate` job with no GCP access (a Cloud Build
  runs as the project's compute account, which holds `run.admin`).
- No `--set-env-vars` / `--set-secrets` / `--service-account` / resource
  flags in `gcloud run deploy`: the service keeps its config (secrets mounted
  from Secret Manager, runtime account, limits).
- `--no-invoker-iam-check` instead of `--allow-unauthenticated` (the org
  policy blocks `allUsers`).
- `runs-on: ${{ vars.RUNNER || 'ubuntu-latest' }}`: techtown-infra sets
  `RUNNER` on private repos to switch to the GCP self-hosted runners when the
  Actions minutes run out. Jobs that need Docker stay on `ubuntu-latest`.
- Actions pinned by commit SHA (copy them from the templates).

### Step 4: Read-only checks

```bash
scripts/setup-cicd.sh <hosting|cloudrun|both> <PROJECT_ID> <owner/repo>
# e.g.
scripts/setup-cicd.sh both panini-nano-banana techtown-fr/panini-nano-banana
```

The script writes nothing: no IAM binding, no secret, no variable. It:

1. checks (read only) that the deploy account(s) exist, and says to finish
   step 2 if not;
2. checks (read only) that the APIs the deploy needs are enabled on the
   project, and prints the `gcloud services enable` command for missing ones.
   `run`, `cloudbuild` and `artifactregistry` are not enabled by
   techtown-infra: enabling them is a manual action, traced in
   `MANUAL_ACTIONS.md` ("APIs beyond the CI module");
3. lists the old-convention secrets still on the repo
   (`GCP_SERVICE_ACCOUNT`, `GCP_WORKLOAD_IDENTITY_PROVIDER`, `WIF_PROVIDER`,
   `DEPLOY_SA`), without deleting them: delete one only once no workflow reads
   it (`gh secret delete <NAME> -R <repo>`, with the user's go-ahead);
4. reads the workflows of `<owner/repo>` on GitHub (default branch, through
   `gh api`, so it runs from any directory) and flags those that still use
   `techready-deploy` (broken) or read the provider or account from a secret or
   variable (to migrate).

It needs `gh` authed on the repo and `gcloud` with read access to the project.
Other build-time secrets (Firebase web config, etc.) belong to the app: set
them separately.

### Step 5: Verify

Open a PR: the Hosting job posts a preview URL, the Cloud Run `validate` job
builds the container. Merge to `main`: Hosting goes live
(`https://<PROJECT_ID>.web.app`), Cloud Run deploys and passes the smoke test.

## Full example: `panini-nano-banana`

Hosting (previews, RTDB rules, live, `/api/**` rewritten to the Cloud Run
service `panini-api`) + Cloud Run API from `backend/`. The project was created
outside `folders`, so techtown-fr/techtown-infra#100 adds to
`external_ci_projects`:

```hcl
"panini-nano-banana" = {
  # deploy.yml: Hosting previews on pull requests, Hosting live on main.
  # run.viewer: firebase.json rewrites /api/** to the panini-api Cloud Run service.
  # No apiKeysViewer: usable from any branch, and the Gemini API key is unrestricted.
  repo  = "techtown-fr/panini-nano-banana"
  roles = ["roles/firebasehosting.admin", "roles/run.viewer", "roles/serviceusage.serviceUsageConsumer"]
  # Main only: Cloud Run deploy of the API (deploy-backend.yml), same roles as
  # techtown-fr-website, plus firebasedatabase.admin for the RTDB rules (deploy.yml),
  # so that a pull request cannot read or write the production database.
  main_only_roles = ["roles/artifactregistry.admin", "roles/cloudbuild.builds.editor", "roles/firebasedatabase.admin", "roles/iam.serviceAccountUser", "roles/run.admin", "roles/serviceusage.serviceUsageConsumer", "roles/storage.admin"]
}
```

In the app repo:

- `.github/workflows/deploy.yml` (named before `deploy-firebase.yml` became
  the convention; same content as `templates/deploy-firebase.yml`, RTDB step
  kept): Hosting as
  `github-actions@panini-nano-banana.iam.gserviceaccount.com`, RTDB rules as
  `github-actions-main@panini-nano-banana.iam.gserviceaccount.com` on push to
  `main`, `project_id: panini-nano-banana`, build in `web/`,
  `paths-ignore: backend/**`.
- `.github/workflows/deploy-backend.yml` (from `templates/deploy-cloudrun.yml`):
  `SERVICE: panini-api`, `SOURCE_DIR: backend`, `GCP_REGION: europe-west1`,
  provider inline,
  `service_account: github-actions-main@${{ vars.GCP_PROJECT_ID }}.iam.gserviceaccount.com`
  (it reads the project from the repo variable `GCP_PROJECT_ID`; the template
  puts it in the workflow `env` instead), backend tests in the `validate` job.
- Repo settings: no GCP secret. The only secrets are the app's build-time
  `PUBLIC_FIREBASE_*`. An old `GCP_WORKLOAD_IDENTITY_PROVIDER` secret is left
  over from before the switch to inline: unused, `setup-cicd.sh` reports it.

Other real references: `techtown-fr/techtown-website`
(`.github/workflows/deploy.yml` + `deploy-backend.yml`, project in `folders`)
and `techready-2026` (Hosting + Cloud Run MCP server, `external_ci_projects`).

## Migrating a repo off `techready-deploy` or secret-based settings

1. Still on `techready-deploy`: steps 1 and 2 for its project. Split the roles
   it had: Hosting ones in `roles`, Cloud Run and rules ones in
   `main_only_roles`.
2. In each workflow, write the provider and the account inline:
   - `workload_identity_provider` instead of
     `${{ secrets.GCP_WORKLOAD_IDENTITY_PROVIDER }}`,
     `${{ secrets.WIF_PROVIDER }}` or `${{ vars.GCP_WIF_PROVIDER }}`;
   - `service_account` (`github-actions@<PROJECT_ID>.iam.gserviceaccount.com`
     for Hosting, `github-actions-main@<PROJECT_ID>.iam.gserviceaccount.com`
     for Cloud Run and rules) instead of `${{ secrets.GCP_SERVICE_ACCOUNT }}`
     or `${{ secrets.DEPLOY_SA }}`;
   - move Cloud Run deploys out of PR jobs.
3. Once the deploys are green, the old secrets can go, with the user's
   go-ahead: `gh secret delete <NAME> -R <repo>`.

## Troubleshooting

- **`Gaia id not found for email github-actions@<project>...`** (or
  `github-actions-main@`): the account does not exist yet. The techtown-infra
  entry is missing, not merged, or merged but **not applied**: step 2.
- **`Permission 'iam.serviceAccounts.getAccessToken' denied` / "unable to
  impersonate"**:
  - `repo` in techtown-infra does not match the repo running the workflow
    (rename, fork, typo);
  - the job uses `github-actions-main@` from a PR or a branch other than
    `main` (by design: deploy Cloud Run from `main` only, rerun on `main`);
  - the repo is not owned by `techtown-fr` (rejected by the provider).
- **Error naming project `690787741524` / `iam-workload-identity`**: the
  workflow still targets the pool project. Set `project_id` on the auth action
  and check that it impersonates `github-actions@<project>`, not
  `techready-deploy`.
- **Workflow still reads `secrets.GCP_SERVICE_ACCOUNT` / `techready-deploy`**:
  retired account, auth fails. Migrate (section above).
- **`workload_identity_provider` empty or invalid**: the workflow reads it
  from a secret or variable that is missing or wrong on the repo. Write the
  provider inline (section above).
- **Firebase Hosting `HTTP Error: 403`**: `roles/firebasehosting.admin`
  missing. If the release fails on a config with a Cloud Run rewrite
  (`run.services.get`): add `roles/run.viewer`.
- **RTDB rules deploy 403**: `roles/firebasedatabase.admin` missing from
  `main_only_roles`, or the step does not use the `github-actions-main`
  credentials (`steps.auth_main.outputs.credentials_file_path`).
- **Firestore rules/indexes 403**: same, with `roles/firebaserules.admin` and
  `roles/datastore.indexAdmin`; enable the `firestore` and `firebaserules` APIs
  on the project.
- **`... API has not been used in project <PROJECT_ID>`**: the module only
  enables `cloudresourcemanager`, `serviceusage`, `firebase` and
  `firebasehosting`. A project owner enables the rest once and records it in
  `MANUAL_ACTIONS.md` (`setup-cicd.sh` prints the command), e.g.
  `gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com --project <PROJECT_ID>`.
- **Cloud Run `--allow-unauthenticated` fails**: the org policy blocks
  `allUsers`; use `--no-invoker-iam-check` (already in the template).
- **Cloud Run validate job: `docker: command not found`**: it ran on the
  self-hosted runner. Keep `runs-on: ubuntu-latest` on Docker jobs.
- **No Firebase Hosting site**:
  `firebase hosting:sites:create <PROJECT_ID> --project <PROJECT_ID>`.
- **Inspect what Terraform granted**:
  `gcloud iam service-accounts get-iam-policy github-actions@<PROJECT_ID>.iam.gserviceaccount.com --project <PROJECT_ID> --format=json`
  (WIF principals) and
  `gcloud projects get-iam-policy <PROJECT_ID> --flatten='bindings[].members' --filter='bindings.members~github-actions' --format='table(bindings.role,bindings.members)'`
  (project roles). Change roles in techtown-infra, never by hand: a manual
  binding stays outside Terraform and nobody reviews it.
