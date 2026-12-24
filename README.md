# GCP Enterprise Landing Zone

Independent reference implementation for a small, regulated-cloud-inspired sandbox. This is a learning and demonstration project, not an employer deployment or a production-certified blueprint. Review and adapt the code before use.

## Design
- Project factory creates host, workload and log archive projects under an existing authorized folder.
- Shared VPC provides a custom-mode regional subnet, Private Google Access, VPC flow logs and service-project attachment.
- Additive subnet IAM grants network access only to explicitly supplied principals.
- Optional organization-policy control prevents creation of user-managed service account keys in the workload project.
- Optional centralized project-log export to a private storage bucket with uniform bucket-level access.
- CI validates Terraform configuration without cloud credentials; local tests validate example inputs.

```mermaid
flowchart TD
  F[Existing sandbox folder] --> H[Host project]
  F --> S[Workload service project]
  F --> L[Log archive project]
  H --> V[Shared VPC and regional subnet]
  S -. attaches to .-> V
  H -->|Selected audit logs| L
  S -->|Selected audit logs| L
  T[Terraform review and plan] --> F
```

## Prerequisites
Terraform 1.9+, Google Cloud SDK, a sandbox organization folder, linked billing account, globally unique project IDs, and authorized credentials. The operator needs narrow permissions to create projects, link billing, enable APIs, manage Shared VPC, configure project policies and maintain IAM and logging. Obtain these from the organization administrator; do not grant broad Owner roles just to run this example.

## Run offline and validate
```sh
python -m unittest discover -s tests -v
terraform -chdir=environments/sandbox init -backend=false
terraform -chdir=environments/sandbox validate
```

## Optional sandbox plan
1. Read architecture/decisions.md and review cost, access and deletion implications.
2. Copy environments/sandbox/terraform.tfvars.example to terraform.tfvars and fill in values for **your own authorized sandbox**. Never commit the populated file.
3. Authenticate locally with `gcloud auth application-default login`. Use short-lived credentials, not downloaded service account keys.
4. Run `terraform -chdir=environments/sandbox plan -out=plan.tfplan`.
5. Review every change and estimate costs before any apply. No automatic apply is enabled.

Actual cloud deployment has not been tested with live credentials. Some APIs may require an organization admin to pre-enable services or grant service-agent permissions. Billing, log storage and data retention may incur costs. Avoid enabling centralized logging in production until routing and retention requirements are reviewed. Configure an approved encrypted remote backend with locking and restricted access before team use; never commit state or plan files. The sandbox uses local state for demonstration only.

## Project roadmap
- Expand CIDR overlap and policy-as-code checks.
- Add organization-level aggregated sinks only after security review.
- Add separate dev/prod folders, remote state bootstrap and Workload Identity Federation.
- Add GKE provisioning and policy testing as separate modules.

## References
- [Enterprise foundations blueprint](https://cloud.google.com/architecture/blueprints/security-foundations)
- [Shared VPC](https://cloud.google.com/vpc/docs/shared-vpc)
- [Terraform Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
