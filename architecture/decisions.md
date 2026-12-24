# Architecture decisions and limitations

## ADR-001: Separation of duties
Create three projects in an existing sandbox folder: network host, workload service and archive. The design does not create or modify an enterprise-wide organization hierarchy. Production deployments typically require separate environments, approved folder structure, security boundaries and service identities.

## ADR-002: Shared VPC and least privilege
Use a custom-mode VPC, private access to Google APIs, VPC flow logging and no blanket inbound firewall rule. The service project attachment does not grant network access automatically: explicitly grant compute.networkUser at subnet scope to approved workload identities. No Cloud NAT or public-IP workloads are provisioned. Default routes and implied firewall rules can still exist; enforce approved egress policies and restrictions before running workloads.

## ADR-003: IAM and policy
Additive IAM avoids replacing an entire policy. The optional project-level boolean policy blocks user-managed service account key creation. Review inherited organization policies and exceptions before use. Restrict the Terraform identity; never grant public principals or Owner/Editor roles.

## ADR-004: Logging
The optional sink exports Admin Activity and System Event audit logs to a non-public archive bucket. Source project logging remains enabled. Configure retention and deletion policies based on approved requirements. This is not a compliance certification or immutable WORM archive. Archive access is a separate concern.

## ADR-005: Delivery and operations
CI uses only read-only validation; authenticated planning and applying are separate authorized steps. Never run untrusted pull-request code with cloud credentials. In a real deployment use a protected environment, short-lived identity federation, remote state locking, centralized review and rollback planning. New projects are protected against accidental destruction; decommission them only after review.
