variable "project_number" { type = string }
resource "google_org_policy_policy" "prevent_key_creation" {
  parent = "projects/${var.project_number}"
  name   = "projects/${var.project_number}/policies/iam.disableServiceAccountKeyCreation"
  spec {
    rules {
      enforce = "TRUE"
    }
  }
}
