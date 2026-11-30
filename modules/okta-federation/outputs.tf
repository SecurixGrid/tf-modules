output "saml_provider_arn" {
  description = "ARN of the Okta SAML provider"
  value       = aws_iam_saml_provider.okta.arn
}
