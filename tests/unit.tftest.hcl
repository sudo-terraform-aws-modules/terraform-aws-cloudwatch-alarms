mock_provider "aws" {}

run "defaults_one_alarm" {
  command = plan

  variables {
    default_alarm_actions = ["arn:aws:sns:us-east-1:111122223333:ops"]
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
      }
    }
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.this) == 1
    error_message = "Expected exactly one metric alarm."
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this["cpu-high"].treat_missing_data == "missing"
    error_message = "Expected default treat_missing_data to resolve to missing."
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this["cpu-high"].alarm_actions == toset(["arn:aws:sns:us-east-1:111122223333:ops"])
    error_message = "Expected per-alarm alarm_actions to inherit default_alarm_actions."
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this["cpu-high"].alarm_name == "cpu-high"
    error_message = "Expected alarm_name to equal the map key when alarm_name_prefix is empty."
  }
}

run "alarm_name_prefix_applied" {
  command = plan

  variables {
    alarm_name_prefix = "prod-webapp-"
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
      }
    }
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this["cpu-high"].alarm_name == "prod-webapp-cpu-high"
    error_message = "Expected alarm_name_prefix to be prepended to the alarm_name."
  }
}

run "per_alarm_actions_override_default" {
  command = plan

  variables {
    default_alarm_actions = ["arn:aws:sns:us-east-1:111122223333:ops"]
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
        alarm_actions       = ["arn:aws:sns:us-east-1:111122223333:pager"]
      }
    }
  }

  assert {
    condition     = aws_cloudwatch_metric_alarm.this["cpu-high"].alarm_actions == toset(["arn:aws:sns:us-east-1:111122223333:pager"])
    error_message = "Expected per-alarm alarm_actions to override default_alarm_actions."
  }
}

run "rejects_bad_comparison_operator" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "WayOverThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
      }
    }
  }

  expect_failures = [var.alarms]
}

run "rejects_bad_statistic" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Mean"
        period              = 60
        threshold           = 80
      }
    }
  }

  expect_failures = [var.alarms]
}

run "rejects_bad_treat_missing_data" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
        treat_missing_data  = "neverBreach"
      }
    }
  }

  expect_failures = [var.alarms]
}

run "rejects_both_statistic_and_metric_query" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        statistic           = "Average"
        period              = 60
        threshold           = 80
        metric_query = [
          {
            id          = "e1"
            expression  = "100"
            return_data = true
          },
        ]
      }
    }
  }

  expect_failures = [var.alarms]
}

run "rejects_neither_statistic_nor_metric_query" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        period              = 60
        threshold           = 80
      }
    }
  }

  expect_failures = [var.alarms]
}

run "composite_alarm_builds" {
  command = plan

  variables {
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
      }
    }
    composite_alarms = {
      "degraded" = {
        alarm_rule        = "ALARM(cpu-high)"
        alarm_description = "Service degraded."
      }
    }
  }

  assert {
    condition     = length(aws_cloudwatch_composite_alarm.this) == 1
    error_message = "Expected the composite alarm to be created."
  }

  assert {
    condition     = aws_cloudwatch_composite_alarm.this["degraded"].alarm_rule == "ALARM(cpu-high)"
    error_message = "Expected alarm_rule to be passed through."
  }
}

run "create_false_no_resources" {
  command = plan

  variables {
    create = false
    alarms = {
      "cpu-high" = {
        comparison_operator = "GreaterThanOrEqualToThreshold"
        evaluation_periods  = 2
        metric_name         = "CPUUtilization"
        namespace           = "AWS/EC2"
        statistic           = "Average"
        period              = 60
        threshold           = 80
      }
    }
    composite_alarms = {
      "degraded" = {
        alarm_rule = "ALARM(cpu-high)"
      }
    }
  }

  assert {
    condition     = length(aws_cloudwatch_metric_alarm.this) == 0
    error_message = "Expected no metric alarms when create = false."
  }

  assert {
    condition     = length(aws_cloudwatch_composite_alarm.this) == 0
    error_message = "Expected no composite alarms when create = false."
  }
}
