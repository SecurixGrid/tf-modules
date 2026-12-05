# github-oidc

This module lets GitHub Actions get temporary AWS credentials without storing access keys. It sets up GitHub as a trusted IdP in an account and creates a read-only role that pull request runs from a single repo can use to run `terraform plan`.

## What it creates

- The OIDC provider for `token.actions.githubusercontent.com`, trusting only the audience `sts.amazonaws.com`.
- A role called `github-tf-plan` with a 1-hour maximum session.
- A managed `ReadOnlyAccess` policy on that role.
- An inline policy that lets the role decrypt the KMS key protecting Terraform state. `ReadOnlyAccess` doesn't cover that.

## How the trust works

The role can only be assumed if GitHub's token has the right audience and the exact subject `<subject_prefix>:pull_request`. Both are matched with `StringEquals`, with no wildcards. Anything else is denied, including other branches, other repos and other triggers.

## Inputs

| Name | Description |
|---|---|
| `subject_prefix` | Identity of the repo, in the form `repo:ORG@ORG_ID/REPO@REPO_ID`. Must start with `repo:` and can't contain `*`. |
| `state_kms_key_arn` | ARN of the KMS key that encrypts the Terraform state bucket. |

Note: Newer repos use numeric IDs in the subject. Check yours with `gh api repos/ORG/REPO/actions/oidc/customization/sub`.

## Outputs

| Name | Description |
|---|---|
| `plan_role_arn` | ARN of the plan role, for the workflow to assume. |

## Example

```hcl
module "github_oidc" {
  source = "git::https://github.com/ORG/tf-modules.git//modules/github-oidc?ref=<commit-sha>"

  subject_prefix    = "repo:ORG@123456/REPO@7890123"
  state_kms_key_arn = "arn:aws:kms:us-east-2:123456789012:key/12345678-1234-1234-1234-123456789012"
}
```

## Security notes

- Anyone who can open a pull request in the repo can edit the workflow and run it as this role. This is why the role is read-only on purpose. Don't add write permissions to it.
- `ReadOnlyAccess` is broad. It can read data across the account, including the state bucket. Narrowing it to what `plan` actually needs is a planned improvement.
- The role can't write to the state bucket, so plans must run with `-lock=false`.
- AWS allows one GitHub provider per account, so this module can only be deployed once in each account.
- Applying changes needs a separate role, limited to `main` and an approval step. This module doesn't create it.

## Tests

Run `terraform test` in this folder. The tests use a mocked AWS provider and check the session length, the trusted audience, the read-only policy, the exact trust subject and the way it is matched. They also check that a bad prefix, a prefix with a wildcard and a malformed key ARN are all rejected.
