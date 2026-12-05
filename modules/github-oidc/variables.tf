variable "subject_prefix" {
  description = "The prefix for the Github repo org connecting with AWS using OIDC"
  type        = string

  validation {
    condition     = startswith(var.subject_prefix, "repo:")
    error_message = "Subject prefix value must start with repo:"
  }

  validation {
    condition     = !strcontains(var.subject_prefix, "*")
    error_message = "The subject_prefix cannot be a wildcard (*)."
  }
}
variable "state_kms_key_arn" {
  description = "The arn of the state AWS KMS key."
  type        = string

  validation {
    condition     = can(regex("^arn:aws(-[a-z]+)*:kms:[a-z0-9-]+:[0-9]{12}:key/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.state_kms_key_arn))
    error_message = "Must be a valid AWS KMS key ARN (e.g., arn:aws:kms:us-east-1:123456789012:key/1234abcd-12ab-34cd-56ef-1234567890ab)."
  }
}
