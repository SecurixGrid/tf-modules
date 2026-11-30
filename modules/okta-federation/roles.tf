data "aws_iam_policy_document" "okta_trust" {
  statement {
    actions = ["sts:AssumeRoleWithSAML"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_saml_provider.okta.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "SAML:aud"
      values   = ["https://signin.aws.amazon.com/saml"]
    }
  }
}

resource "aws_iam_role" "read" {
  name                 = "federated-read"
  assume_role_policy   = data.aws_iam_policy_document.okta_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "read" {
  role       = aws_iam_role.read.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_role" "admin" {
  name                 = "federated-admin"
  assume_role_policy   = data.aws_iam_policy_document.okta_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "admin" {
  ##checkov:skip=CKV_AWS_274: Homelab admin role. Requires a separate Okta admin group with MFA. Review by 2026-12-10.
  role       = aws_iam_role.admin.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
