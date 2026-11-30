# okta-federation

Lets people sign in to an AWS account through Okta using SAML, so nobody needs an IAM user with a console password.

I built this for my homelab. In a company with several AWS accounts, I'd connect Okta to IAM Identity Center instead.

## Usage

```hcl
module "okta_federation" {
  source = "../../modules/okta-federation" # adjust to where you call it from

  saml_metadata_document = file(pathexpand("~/okta-lab/okta-metadata.xml"))
}
```

The AWS provider is configured by the caller. Requires Terraform 1.10 or later (below 2.0) and AWS provider 6.x.

Keep the metadata file out of the repo.

## Input

`saml_metadata_document` (string, required): the SAML metadata XML from the Okta AWS app.

## Output

`saml_provider_arn`: paste this into the Okta app's sign-on settings.

## What gets created

- A SAML provider named `Okta`
- `federated-read` role with `ReadOnlyAccess`
- `federated-admin` role with `AdministratorAccess`
- `OktaSSOuser` IAM user in the `okta-sync` group, which can only list roles and account aliases

Both roles have a one hour maximum session.

## Setup in Okta

These steps aren't handled by Terraform.

1. Create the access key for the sync user:
   `aws iam create-access-key --user-name OktaSSOuser`
2. Put the key straight into the Okta app's provisioning settings. Don't save it anywhere else, and don't run this where the output gets logged.
3. Add the provider ARN to the app and set the session to one hour.
4. Require MFA in the app's sign-on policy.
5. Give `federated-admin` only to a separate admin group.

The module does not enforce MFA or limit who gets which role. That has to be set up and tested in Okta.

## Security exceptions

| Check | Why it's skipped | Review or removal |
|---|---|---|
| `CKV_AWS_273` (IAM user) | Okta needs an access key to list roles | Delete user and key by 2026-12-10 |
| `CKV_AWS_274` (admin policy) | Admin role for homelab work | Review by 2026-12-10 |

## Testing

```bash
terraform init -backend=false
terraform test
```

Run these from the module folder. The test uses a mock AWS provider, so it needs no credentials and creates nothing. It checks session length and the main policy actions. It doesn't prove the configuration will apply in a real account.
