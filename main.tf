locals {
  alarms_resolved = {
    for k, a in var.alarms : k => {
      comparison_operator                   = a.comparison_operator
      evaluation_periods                    = a.evaluation_periods
      metric_name                           = a.metric_name
      namespace                             = a.namespace
      statistic                             = a.statistic
      extended_statistic                    = a.extended_statistic
      period                                = a.period
      threshold                             = a.threshold
      threshold_metric_id                   = a.threshold_metric_id
      dimensions                            = a.dimensions
      datapoints_to_alarm                   = a.datapoints_to_alarm
      alarm_description                     = a.alarm_description
      unit                                  = a.unit
      evaluate_low_sample_count_percentiles = a.evaluate_low_sample_count_percentiles
      metric_query                          = a.metric_query
      treat_missing_data                    = a.treat_missing_data != null ? a.treat_missing_data : var.default_treat_missing_data
      actions_enabled                       = a.actions_enabled != null ? a.actions_enabled : var.default_actions_enabled
      alarm_actions                         = a.alarm_actions != null ? a.alarm_actions : var.default_alarm_actions
      ok_actions                            = a.ok_actions != null ? a.ok_actions : var.default_ok_actions
      insufficient_data_actions             = a.insufficient_data_actions != null ? a.insufficient_data_actions : var.default_insufficient_data_actions
      tags                                  = merge(var.tags, a.tags != null ? a.tags : {})
    }
  }

  composite_alarms_resolved = {
    for k, c in var.composite_alarms : k => {
      alarm_rule                = c.alarm_rule
      alarm_description         = c.alarm_description
      actions_enabled           = c.actions_enabled != null ? c.actions_enabled : var.default_actions_enabled
      alarm_actions             = c.alarm_actions != null ? c.alarm_actions : var.default_alarm_actions
      ok_actions                = c.ok_actions != null ? c.ok_actions : var.default_ok_actions
      insufficient_data_actions = c.insufficient_data_actions != null ? c.insufficient_data_actions : var.default_insufficient_data_actions
      actions_suppressor        = c.actions_suppressor
      tags                      = merge(var.tags, c.tags != null ? c.tags : {})
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = var.create ? local.alarms_resolved : {}

  alarm_name                            = "${var.alarm_name_prefix}${each.key}"
  comparison_operator                   = each.value.comparison_operator
  evaluation_periods                    = each.value.evaluation_periods
  metric_name                           = each.value.metric_name
  namespace                             = each.value.namespace
  statistic                             = each.value.statistic
  extended_statistic                    = each.value.extended_statistic
  period                                = each.value.period
  threshold                             = each.value.threshold
  threshold_metric_id                   = each.value.threshold_metric_id
  dimensions                            = each.value.dimensions
  datapoints_to_alarm                   = each.value.datapoints_to_alarm
  alarm_description                     = each.value.alarm_description
  unit                                  = each.value.unit
  treat_missing_data                    = each.value.treat_missing_data
  evaluate_low_sample_count_percentiles = each.value.evaluate_low_sample_count_percentiles
  actions_enabled                       = each.value.actions_enabled
  alarm_actions                         = each.value.alarm_actions
  ok_actions                            = each.value.ok_actions
  insufficient_data_actions             = each.value.insufficient_data_actions

  dynamic "metric_query" {
    for_each = each.value.metric_query != null ? each.value.metric_query : []
    content {
      id          = metric_query.value.id
      account_id  = metric_query.value.account_id
      expression  = metric_query.value.expression
      label       = metric_query.value.label
      return_data = metric_query.value.return_data
      period      = metric_query.value.period

      dynamic "metric" {
        for_each = metric_query.value.metric != null ? [metric_query.value.metric] : []
        content {
          metric_name = metric.value.metric_name
          namespace   = metric.value.namespace
          period      = metric.value.period
          stat        = metric.value.stat
          unit        = metric.value.unit
          dimensions  = metric.value.dimensions
        }
      }
    }
  }

  tags = each.value.tags
}

resource "aws_cloudwatch_composite_alarm" "this" {
  for_each = var.create ? local.composite_alarms_resolved : {}

  alarm_name                = "${var.alarm_name_prefix}${each.key}"
  alarm_rule                = each.value.alarm_rule
  alarm_description         = each.value.alarm_description
  actions_enabled           = each.value.actions_enabled
  alarm_actions             = each.value.alarm_actions
  ok_actions                = each.value.ok_actions
  insufficient_data_actions = each.value.insufficient_data_actions

  dynamic "actions_suppressor" {
    for_each = each.value.actions_suppressor != null ? [each.value.actions_suppressor] : []
    content {
      alarm            = actions_suppressor.value.alarm
      extension_period = actions_suppressor.value.extension_period
      wait_period      = actions_suppressor.value.wait_period
    }
  }

  tags = each.value.tags

  depends_on = [aws_cloudwatch_metric_alarm.this]
}
