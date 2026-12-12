output "app_security_group_id" {
  description = "Security Group ID of the application tier"
  value       = aws_security_group.app.id
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.app.name
}
