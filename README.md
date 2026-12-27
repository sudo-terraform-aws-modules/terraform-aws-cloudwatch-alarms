<!-- prettier-ignore-start -->
# terraform-aws-cloudwatch-alarms

| [![Terraform CI](https://github.com/sudo-terraform-aws-modules/terraform-aws-cloudwatch-alarms/actions/workflows/main.yml/badge.svg)](https://github.com/sudo-terraform-aws-modules/terraform-aws-cloudwatch-alarms/actions/workflows/main.yml) | [![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.6-7B42BC?logo=terraform)](versions.tf) | [![AWS provider](https://img.shields.io/badge/aws%20provider-%3E%3D6.0-FF9900)](versions.tf) | [![License](https://img.shields.io/github/license/sudo-terraform-aws-modules/terraform-aws-cloudwatch-alarms)](LICENSE) |
| --- | --- | --- | --- |

<img width="600" alt="SUDO x AWS" src="https://github.com/user-attachments/assets/f7044ff9-afce-4811-91c6-2f3c95635abb" />

Terraform module that creates Amazon CloudWatch metric alarms and composite alarms from a typed map.

The module is a pure wrapper around `aws_cloudwatch_metric_alarm` and `aws_cloudwatch_composite_alarm`. It does not create SNS topics or any other action target. Callers pass SNS topic ARNs (or any other supported action ARN) as `default_alarm_actions`, `default_ok_actions` and `default_insufficient_data_actions`, which every alarm inherits unless it sets its own override.

The defaults treat missing data as `missing`, enable alarm actions, and apply the module-level actions to every alarm. Every input is validated against an allowlist; a bad `comparison_operator`, `statistic` or `treat_missing_data` fails at plan time with a message that names the exact value to set.

## Usage

```hcl
module "alarms" {
  source  = "sudo-terraform-aws-modules/cloudwatch-alarms/aws"
  version = "1.0.0"

  default_alarm_actions = [module.ops_sns.arn]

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
```

See [examples/minimal](examples/minimal) and [examples/complete](examples/complete).

## Things to know before you apply

**Caller owns the action ARNs.** This module does not create the SNS topics, Lambda functions, or Auto Scaling policies you reference in `*_actions`. Create them separately (for example with `terraform-aws-sns-topic`) and pass the ARNs in.

**Exactly one data source per alarm.** Every entry in `var.alarms` must set exactly one of `statistic`, `extended_statistic`, or `metric_query`. Setting two or none fails at plan time.

**Composite alarms depend on the metric alarms by name.** `alarm_rule` references other alarms by name string. The module adds a `depends_on` from composite alarms to metric alarms so creates are ordered correctly inside this module, but cross-module alarm references must be ordered by the caller.

**`actions_suppressor` is a block, not an attribute.** When set, all three of `alarm`, `extension_period` and `wait_period` must be provided (type-enforced).

<!-- prettier-ignore-end -->

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0 |

## Providers

No providers.

## Modules

No modules.

## Resources

No resources.

## Inputs

No inputs.

## Outputs

No outputs.
<!-- END_TF_DOCS -->
