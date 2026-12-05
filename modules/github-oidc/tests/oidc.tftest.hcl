mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  subject_prefix    = "repo:SecurixGrid@123/tf-live@456"
  state_kms_key_arn = "arn:aws:kms:us-east-2:123456789012:key/12345678-1234-1234-1234-123456789012"
}

run "role_and_provider_are_locked_down" {
  command = plan

  assert {
    condition     = aws_iam_role.plan.max_session_duration == 3600
    error_message = "Sessions must stay at one hour."
  }

  assert {
    condition     = toset(aws_iam_openid_connect_provider.github.client_id_list) == toset(["sts.amazonaws.com"])
    error_message = "Only the AWS STS audience may be trusted."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.plan_read.policy_arn == "arn:aws:iam::aws:policy/ReadOnlyAccess"
    error_message = "The plan role must stay read-only."
  }

  assert {
    condition = toset(flatten([
      for c in data.aws_iam_policy_document.trust.statement[0].condition :
      tolist(c.values) if c.variable == "token.actions.githubusercontent.com:sub"
    ])) == toset(["repo:SecurixGrid@123/tf-live@456:pull_request"])
    error_message = "The trust policy must accept only this repository's pull request subject."
  }

  assert {
    condition = toset([
      for c in data.aws_iam_policy_document.trust.statement[0].condition :
      c.test if c.variable == "token.actions.githubusercontent.com:sub"
    ]) == toset(["StringEquals"])
    error_message = "The subject must be matched exactly, never with StringLike."
  }
}

run "rejects_prefix_without_repo" {
  command = plan

  variables {
    subject_prefix = "SecurixGrid@123/tf-live@456"
  }

  expect_failures = [var.subject_prefix]
}

run "rejects_wildcard_prefix" {
  command = plan

  variables {
    subject_prefix = "repo:SecurixGrid@*"
  }

  expect_failures = [var.subject_prefix]
}

run "rejects_bad_key_arn" {
  command = plan

  variables {
    state_kms_key_arn = "not-an-arn"
  }

  expect_failures = [var.state_kms_key_arn]
}
