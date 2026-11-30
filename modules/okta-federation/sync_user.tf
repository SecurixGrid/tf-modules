data "aws_iam_policy_document" "okta_sync" {
  statement {
    actions = [
      "iam:ListRoles",
      "iam:ListAccountAliases"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_user" "okta_sync" {
  #checkov:skip=CKV_AWS_273: Okta role sync needs an access key. List-only permissions. Delete by 2026-12-10.
  name = "OktaSSOuser"
}


resource "aws_iam_group" "okta_sync" {
  name = "okta-sync"
}

resource "aws_iam_group_policy" "okta_sync" {
  name   = "okta-list-roles"
  group  = aws_iam_group.okta_sync.name
  policy = data.aws_iam_policy_document.okta_sync.json
}

resource "aws_iam_user_group_membership" "okta_sync" {
  user   = aws_iam_user.okta_sync.name
  groups = [aws_iam_group.okta_sync.name]
}
