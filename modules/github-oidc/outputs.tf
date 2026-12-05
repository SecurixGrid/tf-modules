output "plan_role_arn" {
  description = "The arn of the Github read only plan role."
  value       = aws_iam_role.plan.arn
}
