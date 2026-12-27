variable "create" {
  description = "Set to false to skip creating any resources in this module. All other inputs are still evaluated for validation."
  type        = bool
  default     = true
  nullable    = false
}

variable "alarm_name_prefix" {
  description = "Prefix prepended to every alarm name created by this module. Useful for environment or stack scoping. Keep the combined name under 255 characters."
  type        = string
  default     = ""
  nullable    = false
}

variable "default_alarm_actions" {
  description = "Default list of action ARNs executed when any alarm transitions to ALARM. Applied when a per-alarm alarm_actions is null. Pass SNS topic ARNs from terraform-aws-sns-topic."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "default_ok_actions" {
  description = "Default list of action ARNs executed when any alarm transitions to OK. Applied when a per-alarm ok_actions is null."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "default_insufficient_data_actions" {
  description = "Default list of action ARNs executed when any alarm transitions to INSUFFICIENT_DATA. Applied when a per-alarm insufficient_data_actions is null."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "default_actions_enabled" {
  description = "Default actions_enabled flag for every alarm. Per-alarm actions_enabled overrides this when not null."
  type        = bool
  default     = true
  nullable    = false
}

variable "default_treat_missing_data" {
  description = "Default treat_missing_data for metric alarms. Per-alarm treat_missing_data overrides this when not null. Allowed values: breaching, notBreaching, ignore, missing."
  type        = string
  default     = "missing"
  nullable    = false
  validation {
    condition     = contains(["breaching", "notBreaching", "ignore", "missing"], var.default_treat_missing_data)
    error_message = "default_treat_missing_data must be one of: breaching, notBreaching, ignore, missing."
  }
}

variable "alarms" {
  description = <<-EOT
    Map of metric alarms to create, keyed by a short logical name that becomes the alarm_name (after alarm_name_prefix).
    Each alarm must set exactly one of statistic, extended_statistic, or metric_query. comparison_operator is required.
    Caller provides SNS or other action ARNs via alarm_actions / ok_actions / insufficient_data_actions; leave them null to inherit the module defaults.
  EOT
  type = map(object({
    comparison_operator                   = string
    evaluation_periods                    = number
    metric_name                           = optional(string)
    namespace                             = optional(string)
    statistic                             = optional(string)
    extended_statistic                    = optional(string)
    period                                = optional(number)
    threshold                             = optional(number)
    threshold_metric_id                   = optional(string)
    dimensions                            = optional(map(string))
    treat_missing_data                    = optional(string)
    datapoints_to_alarm                   = optional(number)
    alarm_description                     = optional(string)
    unit                                  = optional(string)
    actions_enabled                       = optional(bool)
    alarm_actions                         = optional(list(string))
    ok_actions                            = optional(list(string))
    insufficient_data_actions             = optional(list(string))
    evaluate_low_sample_count_percentiles = optional(string)
    metric_query = optional(list(object({
      id          = string
      account_id  = optional(string)
      expression  = optional(string)
      label       = optional(string)
      return_data = optional(bool)
      period      = optional(number)
      metric = optional(object({
        metric_name = string
        namespace   = string
        period      = number
        stat        = string
        unit        = optional(string)
        dimensions  = optional(map(string))
      }))
    })))
    tags = optional(map(string))
  }))
  default  = {}
  nullable = false

  validation {
    condition = alltrue([
      for k, a in var.alarms : contains([
        "GreaterThanOrEqualToThreshold",
        "GreaterThanThreshold",
        "LessThanThreshold",
        "LessThanOrEqualToThreshold",
        "LessThanLowerOrGreaterThanUpperThreshold",
        "LessThanLowerThreshold",
        "GreaterThanUpperThreshold",
      ], a.comparison_operator)
    ])
    error_message = "Every alarm's comparison_operator must be one of: GreaterThanOrEqualToThreshold, GreaterThanThreshold, LessThanThreshold, LessThanOrEqualToThreshold, LessThanLowerOrGreaterThanUpperThreshold, LessThanLowerThreshold, GreaterThanUpperThreshold."
  }

  validation {
    condition = alltrue([
      for k, a in var.alarms :
      a.statistic == null || contains(["SampleCount", "Average", "Sum", "Minimum", "Maximum"], a.statistic)
    ])
    error_message = "Each alarm's statistic (when set) must be one of: SampleCount, Average, Sum, Minimum, Maximum. Leave null and use extended_statistic for percentiles or metric_query for math expressions."
  }

  validation {
    condition = alltrue([
      for k, a in var.alarms :
      a.treat_missing_data == null || contains(["breaching", "notBreaching", "ignore", "missing"], a.treat_missing_data)
    ])
    error_message = "Each alarm's treat_missing_data (when set) must be one of: breaching, notBreaching, ignore, missing. Leave null to inherit default_treat_missing_data."
  }

  validation {
    condition = alltrue([
      for k, a in var.alarms :
      a.evaluate_low_sample_count_percentiles == null || contains(["ignore", "evaluate"], a.evaluate_low_sample_count_percentiles)
    ])
    error_message = "Each alarm's evaluate_low_sample_count_percentiles (when set) must be one of: ignore, evaluate."
  }

  validation {
    condition = alltrue([
      for k, a in var.alarms :
      ((a.statistic != null ? 1 : 0)
        + (a.extended_statistic != null ? 1 : 0)
      + ((a.metric_query != null && length(coalesce(a.metric_query, [])) > 0) ? 1 : 0)) == 1
    ])
    error_message = "Each alarm must set exactly one of statistic, extended_statistic, or metric_query. Pick the data source: a single statistic, a percentile (extended_statistic), or a metric math expression (metric_query)."
  }
}

variable "composite_alarms" {
  description = <<-EOT
    Map of composite alarms to create, keyed by a short logical name that becomes the alarm_name (after alarm_name_prefix).
    alarm_rule is a CloudWatch composite expression using the ALARM(), OK() and INSUFFICIENT_DATA() functions. See the AWS docs for syntax.
  EOT
  type = map(object({
    alarm_rule                = string
    alarm_description         = optional(string)
    actions_enabled           = optional(bool)
    alarm_actions             = optional(list(string))
    ok_actions                = optional(list(string))
    insufficient_data_actions = optional(list(string))
    actions_suppressor = optional(object({
      alarm            = string
      extension_period = number
      wait_period      = number
    }))
    tags = optional(map(string))
  }))
  default  = {}
  nullable = false
}

variable "tags" {
  description = "Tags merged into every alarm (metric and composite). Per-alarm tags from the alarms or composite_alarms map take precedence on matching keys."
  type        = map(string)
  default     = {}
  nullable    = false
}
