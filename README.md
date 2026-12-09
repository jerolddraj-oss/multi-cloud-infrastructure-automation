# Multi-Cloud Infrastructure Automation

Self-service infrastructure deployment orchestration using n8n, GitHub Actions, Terraform, and Ansible.

## Repository layout

- `.github/workflows/deploy.yml` — GitHub Actions deployment entry point.
- `terraform/modules/{azure,aws,gcp}` — reusable cloud-specific modules for networking, compute, and storage.
- `terraform/environments/{dev,staging,prod}` — environment-specific Terraform roots.
- `terraform/versions.tf` — Terraform and provider version constraints.
- `ansible/inventory` — inventory configuration.
- `ansible/playbooks` — site, Windows, and Linux playbooks.
- `ansible/roles` — common, monitoring, security, and patching roles.

## Safety

The initial deployment workflow should validate and plan only until cloud authentication, remote state, and environment protections have been configured. Never commit credentials, state files, private keys, or generated plan files.

Production apply and all destroy operations must require an explicit approval gate. Use GitHub OIDC federation for cloud authentication where supported.
