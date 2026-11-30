mock_provider "aws" {
  # the fake provider must return valid JSON
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  # dummy value: AWS requires at least 1000 characters
  saml_metadata_document = join("", [for i in range(1000) : "x"])
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = aws_iam_role.read.max_session_duration == 3600
    error_message = "Read role session must be 1 hour"
  }

  assert {
    condition     = aws_iam_role.admin.max_session_duration == 3600
    error_message = "Admin role session must be 1 hour"
  }

  assert {
    condition     = toset(data.aws_iam_policy_document.okta_sync.statement[0].actions) == toset(["iam:ListRoles", "iam:ListAccountAliases"])
    error_message = "Sync policy must allow only the two list actions"
  }

  assert {
    condition     = toset(data.aws_iam_policy_document.okta_trust.statement[0].actions) == toset(["sts:AssumeRoleWithSAML"])
    error_message = "Trust policy must allow only SAML sign-in"
  }
}
