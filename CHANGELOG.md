# Changelog

All notable changes to this module are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the module uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-27

### Added

- Initial release.
- `aws_cloudwatch_metric_alarm` created per key in `var.alarms` with `for_each` and typed `object()` schema.
- `aws_cloudwatch_composite_alarm` created per key in `var.composite_alarms` with optional `actions_suppressor` block.
- Shared `default_alarm_actions`, `default_ok_actions`, `default_insufficient_data_actions`, `default_actions_enabled` and `default_treat_missing_data` with per-alarm override when not null.
- `alarm_name_prefix` prepended to every alarm name to support environment or stack scoping.
- `metric_query` support for metric math and anomaly detection, including the nested `metric` block and `account_id` for cross-account alarms.
- Variable validations using allowlists for `comparison_operator`, `statistic`, `treat_missing_data` and `evaluate_low_sample_count_percentiles`.
- Exactly-one validation across `statistic`, `extended_statistic` and `metric_query`.
- `create = false` short-circuit that skips every resource but still validates inputs.
- Unit test suite using `terraform test` with `mock_provider "aws"`.

[1.0.0]: https://github.com/sudo-terraform-aws-modules/terraform-aws-cloudwatch-alarms/releases/tag/v1.0.0
