# Multi-Cloud Infrastructure Automation

A self-service infrastructure automation foundation using **n8n, GitHub Actions, Terraform, and Ansible**. GitHub Actions performs CI validation; n8n receives GitHub workflow events and coordinates failure diagnosis and human-reviewed remediation.

## Current implementation status

- GitHub Actions: Terraform formatting and validation for the Azure development root.
- Terraform: an Azure development root is implemented; AWS and GCP module directories are currently scaffolds/placeholders.
- Ansible: starter playbooks and common/monitoring roles are present; additional roles and inventories are still to be implemented.
- n8n: the failure-diagnosis workflow consumes GitHub `workflow_run` webhook events. The workflow export is maintained in n8n; this repository documents its event contract.

## Repository layout

- `.github/workflows/deploy.yml` — Terraform validation workflow.
- `terraform/environments/dev` — current Azure development Terraform root.
- `terraform/environments/staging` and `terraform/environments/prod` — environment placeholders.
- `terraform/modules/{azure,aws,gcp}` — cloud module scaffolds; not all modules are implemented yet.
- `terraform/versions.tf` — Terraform and provider version constraints.
- `ansible/inventory` — inventory placeholder.
- `ansible/playbooks` — site, Windows, and Linux starter playbooks.
- `ansible/roles` — current common and monitoring role scaffolds.
- `docs/n8n-github-actions-failure-diagnosis.md` — GitHub-to-n8n event contract and safe test procedure.

## CI behavior

The `Terraform Validation` workflow runs on:
- Pushes to `main` and `test/**` branches.
- Pull requests targeting `main`.
- Manual `workflow_dispatch`.

It runs `terraform fmt -check -recursive`, then initializes and validates `terraform/environments/dev` using `terraform init -backend=false`. This is validation-only: it does not authenticate to Azure, generate a Terraform plan, apply infrastructure, or destroy resources.

## n8n failure-diagnosis integration

The repository webhook should subscribe to **Workflow runs**. n8n receives the GitHub `workflow_run` event and its failure branch is selected only when:

```text
body.action = completed
body.workflow_run.conclusion = failure
```

The webhook endpoint path used by the current n8n workflow is `/webhook/github-deploy-failed`. GitHub calls n8n directly through the configured webhook URL; no callback URL or callback job is required in this GitHub Actions YAML.

See [the integration guide](docs/n8n-github-actions-failure-diagnosis.md) for the event contract and test steps.

## Safety

- Never commit cloud credentials, private keys, Terraform state, or generated plan files.
- Keep CI validation separate from authenticated planning and deployment.
- Do not add an automatic `terraform apply` or `destroy` step to this validation workflow.
- AI-generated changes must be delivered as a draft pull request for human review; do not auto-merge them.
- Keep test failures isolated to `test/**` branches. Do not introduce intentional failures on `main`.
