resource "aws_cloudwatch_event_rule" "schedule" {
  name = "${var.project}-every-5-minutes"
  schedule_expression = "rate(5 minutes)"
}

resource "aws_cloudwatch_event_target" "monitor" {
  rule = aws_cloudwatch_event_rule.schedule.name
  arn = var.lambda_arn
}

resource "aws_lambda_permission" "schedule" {
  action = "lambda:InvokeFunction"
  function_name = var.lambda_name
  principal = "events.amazonaws.com"
  source_arn = aws_cloudwatch_event_rule.schedule.arn
}

resource "aws_cloudwatch_metric_alarm" "unavailable" {
  for_each = toset(var.sites)

  alarm_name = "${var.project}-down-${each.value}"
  namespace = var.project
  metric_name = "SiteFailure"
  dimensions = { Site = each.value }
  statistic = "Sum"
  period = 300
  evaluation_periods = 3
  threshold = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data = "missing"
  alarm_actions = [var.sns_topic_arn]
  ok_actions = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "still_unavailable" {
  for_each = toset(var.sites)

  alarm_name = "${var.project}-still-down-${each.value}"
  namespace = var.project
  metric_name = "SiteFailure"
  dimensions = { Site = each.value }
  statistic = "Sum"
  period = 300
  evaluation_periods = 6
  threshold = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data = "notBreaching"
  alarm_actions = [var.sns_topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name = "${var.project}-lambda-errors"
  namespace = "AWS/Lambda"
  metric_name = "Errors"
  dimensions = { FunctionName = var.lambda_name }
  statistic = "Sum"
  period = 300
  evaluation_periods = 1
  threshold = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data = "notBreaching"
  alarm_actions = [var.sns_topic_arn]
}