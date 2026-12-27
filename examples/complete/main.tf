variable "primary_sns_topic_arn" {
  description = "SNS topic ARN used by most alarms (the on-call channel)."
  type        = string
}

variable "high_sev_sns_topic_arn" {
  description = "Higher-severity SNS topic ARN that one alarm overrides to use."
  type        = string
}

variable "maintenance_alarm_name" {
  description = "Name of an existing alarm used as the composite suppressor (a maintenance window flag)."
  type        = string
}

module "alarms" {
  source = "../.."

  alarm_name_prefix = "prod-webapp-"

  default_alarm_actions             = [var.primary_sns_topic_arn]
  default_ok_actions                = [var.primary_sns_topic_arn]
  default_insufficient_data_actions = [var.primary_sns_topic_arn]
  default_treat_missing_data        = "notBreaching"

  alarms = {
    "cpu-high" = {
      comparison_operator = "GreaterThanOrEqualToThreshold"
      evaluation_periods  = 3
      datapoints_to_alarm = 2
      metric_name         = "CPUUtilization"
      namespace           = "AWS/EC2"
      statistic           = "Average"
      period              = 60
      threshold           = 85
      alarm_description   = "Average CPU over 85 percent."
      dimensions          = { AutoScalingGroupName = "prod-webapp" }
    }

    "memory-p99" = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 5
      metric_name         = "mem_used_percent"
      namespace           = "CWAgent"
      extended_statistic  = "p99"
      period              = 60
      threshold           = 90
      alarm_description   = "99th percentile memory over 90 percent."
    }

    "error-rate-expr" = {
      comparison_operator = "GreaterThanThreshold"
      evaluation_periods  = 2
      threshold           = 5
      alarm_description   = "5XX error rate over 5 percent."
      alarm_actions       = [var.high_sev_sns_topic_arn]

      metric_query = [
        {
          id          = "e1"
          expression  = "m2 / m1 * 100"
          label       = "Error rate (percent)"
          return_data = true
        },
        {
          id = "m1"
          metric = {
            metric_name = "RequestCount"
            namespace   = "AWS/ApplicationELB"
            period      = 60
            stat        = "Sum"
            dimensions  = { LoadBalancer = "app/prod/abc123" }
          }
        },
        {
          id = "m2"
          metric = {
            metric_name = "HTTPCode_Target_5XX_Count"
            namespace   = "AWS/ApplicationELB"
            period      = 60
            stat        = "Sum"
            dimensions  = { LoadBalancer = "app/prod/abc123" }
          }
        },
      ]
    }
  }

  composite_alarms = {
    "service-degraded" = {
      alarm_description = "Composite ALARM when CPU is high and errors are elevated. Suppressed during maintenance."
      alarm_rule        = "ALARM(prod-webapp-cpu-high) AND ALARM(prod-webapp-error-rate-expr)"
      actions_suppressor = {
        alarm            = var.maintenance_alarm_name
        extension_period = 60
        wait_period      = 60
      }
    }
  }

  tags = {
    environment = "prod"
    service     = "webapp"
  }
}

output "alarm_arns" {
  value = module.alarms.alarm_arns
}

output "composite_alarm_arns" {
  value = module.alarms.composite_alarm_arns
}
