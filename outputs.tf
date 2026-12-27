output "alarm_arns" {
  description = "Map of metric alarm key to ARN."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.arn }
}

output "alarm_names" {
  description = "Map of metric alarm key to the resolved alarm_name (including alarm_name_prefix)."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.alarm_name }
}

output "alarm_ids" {
  description = "Map of metric alarm key to AWS resource ID."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.id }
}

output "composite_alarm_arns" {
  description = "Map of composite alarm key to ARN."
  value       = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.arn }
}

output "composite_alarm_names" {
  description = "Map of composite alarm key to the resolved alarm_name (including alarm_name_prefix)."
  value       = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.alarm_name }
}

output "composite_alarm_ids" {
  description = "Map of composite alarm key to AWS resource ID."
  value       = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.id }
}
