# Terraform Docker CI Starter

[![CI](https://github.com/fcbryant156/terraform-docker-ci-starter/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/fcbryant156/terraform-docker-ci-starter/actions/workflows/ci.yml)

A starter template for shipping a containerized Python service to Azure Container Apps. It includes a small FastAPI app, a hardened Docker image, modular Terraform, and a CI pipeline that checks all three without cloud credentials.

## Architecture

```mermaid
flowchart LR
    subgraph ci["GitHub Actions CI, no cloud credentials"]
        tests["pytest"]
        smoke["Docker build and smoke test"]
        iac["Terraform fmt, init, validate"]
        lint["TFLint"]
    end

    dev["Push or pull request"] --> ci

    subgraph azure["Azure resource group"]
        app["Container App"]
        env["Container Apps environment"]
        logs["Log Analytics"]
        appid["App identity"]
        deployid["Deployment identity, optional"]
        env -- hosts --> app
        env -- logs --> logs
        app -- runs as --> appid
    end

    user["Client"] -- HTTPS --> app
    acr["Existing container registry, optional"] -- image --> app
    appid -- AcrPull --> acr
    oidc["GitHub OIDC token"] -. trusted by .-> deployid
    deployid -. Contributor .-> azure
```

CI checks the code but does not deploy it. The deployment identity is there for when you add a deploy workflow.

## What it does

- **Service:** `/healthz` for probes, `/status` for version, environment and uptime, and `/docs` for the API reference.
- **Image:** multi-stage slim build, non-root user, and a built-in health check. Compose adds a read-only filesystem and drops all Linux capabilities.
- **Infrastructure:** separate modules for the app, its identity, and GitHub OIDC, with the same tags on every resource that supports them.
- **No stored secrets:** the app pulls images with a managed identity, and GitHub can deploy with short-lived OIDC tokens.
- **CI:** each check runs as its own job, so a failure points to the part that broke.

## Run locally

You need Docker with Compose.

```bash
docker compose up --build --wait
curl http://localhost:8000/healthz
curl http://localhost:8000/status
docker compose down
```

If port 8000 is taken, set another one: `HOST_PORT=8080 docker compose up --build --wait`.

To work on the app without Docker, use Python 3.15:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements-dev.txt
python -m pytest
uvicorn app.main:app --reload
```

## Check the infrastructure code

You need Terraform 1.11 or later, and [TFLint](https://github.com/terraform-linters/tflint). No Azure account is required.

```bash
cd infra
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint --init
tflint --recursive --config "$PWD/.tflint.hcl"
```

The code also validates with OpenTofu: replace `terraform` with `tofu`. CI uses Terraform, and the committed lock file is for Terraform's registry, so `tofu init` will add its own entries.

## Deploy to Azure

This creates billable resources. You need the Azure CLI, a storage account for Terraform state, and a container registry.

1. Sign in and register the resource providers, once per subscription:

   ```bash
   az login
   export ARM_SUBSCRIPTION_ID="$(az account show --query id --output tsv)"
   az provider register --namespace Microsoft.App
   az provider register --namespace Microsoft.OperationalInsights
   az provider register --namespace Microsoft.ManagedIdentity
   ```

2. Build and push the image. Container Apps needs `linux/amd64`, including when you build on Apple silicon:

   ```bash
   az acr login --name myregistry
   docker build --platform linux/amd64 --build-arg APP_VERSION=1.0.0 \
     --tag myregistry.azurecr.io/status-service:1.0.0 .
   docker push myregistry.azurecr.io/status-service:1.0.0
   ```

3. Fill in your settings. Git ignores both copies:

   ```bash
   cd infra
   cp backend.hcl.example backend.hcl
   cp terraform.tfvars.example terraform.tfvars
   ```

4. Review the plan, then apply it:

   ```bash
   terraform init -backend-config=backend.hcl
   terraform plan -out=release.tfplan
   terraform apply release.tfplan
   terraform output app_url
   ```

Your account needs the Storage Blob Data Contributor role on the state storage, and permission to assign roles on the registry and the new resource group. Terraform state can contain sensitive values, so restrict who can read it.

### Deploy from GitHub Actions

Set `github_oidc_subject` and apply once from your machine. This creates an identity that trusts only that subject. Repositories created since mid-2026 use [immutable subjects](https://learn.microsoft.com/en-us/entra/workload-id/workload-identities-github-immutable-subjects) that include numeric IDs:

```bash
gh api repos/OWNER/REPO \
  --jq '"repo:\(.owner.login)@\(.owner.id)/\(.name)@\(.id):environment:dev"'
```

Older repositories may still use `repo:OWNER/REPO:environment:dev`.

In the deploy workflow:

- Grant the job `id-token: write` and set its `environment` to match the subject.
- Set `ARM_USE_OIDC=true`, `ARM_CLIENT_ID` (from the `github_deploy_client_id` output), `ARM_TENANT_ID` and `ARM_SUBSCRIPTION_ID`. None of these are secrets.
- Give the identity Storage Blob Data Contributor on the state storage, and Reader on the registry if you use one.

The identity is a Contributor on this resource group only and cannot grant roles, so make role changes from your own account.

## Project layout

```text
app/                    FastAPI service and tests
infra/                  Root Terraform configuration
  modules/container_app Container App, environment and logs
  modules/identity      App identity and registry access
  modules/github_oidc   Optional deployment identity
.github/workflows/      CI pipeline
Dockerfile
docker-compose.yml
```
