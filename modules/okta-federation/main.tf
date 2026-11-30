resource "aws_iam_saml_provider" "okta" {
  name                   = "Okta"
  saml_metadata_document = var.saml_metadata_document
}
