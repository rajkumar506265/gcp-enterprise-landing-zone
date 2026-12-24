variable "archive_project" { type = string }
variable "source_projects" { type = map(string) }
variable "location" { type = string }

resource "google_storage_bucket" "archive" {
  project                     = var.archive_project
  name                        = "${var.archive_project}-audit"
  location                    = var.location
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
}

resource "google_logging_project_sink" "audit" {
  for_each               = var.source_projects
  project                = each.value
  name                   = "sandbox-audit-archive"
  destination            = "storage.googleapis.com/${google_storage_bucket.archive.name}"
  unique_writer_identity = true
  filter                 = "log_id(\"cloudaudit.googleapis.com/activity\") OR log_id(\"cloudaudit.googleapis.com/system_event\")"
}
resource "google_storage_bucket_iam_member" "writer" {
  for_each = var.source_projects
  bucket   = google_storage_bucket.archive.name
  role     = "roles/storage.objectCreator"
  member   = google_logging_project_sink.audit[each.key].writer_identity
}
