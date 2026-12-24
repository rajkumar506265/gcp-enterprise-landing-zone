"""Offline repository guardrail checks; not provider or deployment tests."""
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]


class RepositoryChecks(unittest.TestCase):
    def test_no_state_or_credentials(self):
        forbidden = {".tfstate", ".tfplan", ".pem", ".key"}
        for path in ROOT.rglob("*"):
            if path.is_file():
                self.assertNotIn(path.suffix, forbidden, str(path))
                self.assertNotEqual(path.name, "terraform.tfvars")

    def test_safe_defaults(self):
        example = (ROOT / "environments/sandbox/terraform.tfvars.example").read_text()
        self.assertIn("network_users                  = []", example)
        self.assertIn("enable_key_creation_guardrail  = false", example)
        self.assertIn("enable_log_archive            = false", example)
        factory = (ROOT / "modules/project-factory/main.tf").read_text()
        self.assertIn('deletion_policy     = "PREVENT"', factory)

    def test_archive_private_and_no_force_delete(self):
        archive = (ROOT / "modules/cloud-logging/main.tf").read_text()
        self.assertIn('public_access_prevention    = "enforced"', archive)
        self.assertIn("force_destroy               = false", archive)

    def test_ci_does_not_apply(self):
        workflow = (ROOT / ".github/workflows/validate.yml").read_text()
        self.assertIn("validate", workflow)
        self.assertNotIn("terraform apply", workflow)
        self.assertNotIn("terraform destroy", workflow)


if __name__ == "__main__":
    unittest.main()
