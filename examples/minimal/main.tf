variable "sns_topic_arn" {
  description = "SNS topic ARN that receives the alarm action."
  type        = string
}

module "alarms" {
  source = "../.."

  default_alarm_actions = [var.sns_topic_arn]

  alarms = {
    "high-cpu" = {
      comparison_operator = "GreaterThanOrEqualToThreshold"
      evaluation_periods  = 2
      metric_name         = "CPUUtilization"
      namespace           = "AWS/EC2"
      statistic           = "Average"
      period              = 300
      threshold           = 80
      alarm_description   = "CPU over 80 percent for 10 minutes."
    }
  }
}

output "alarm_arns" {
  value = module.alarms.alarm_arns
}
