locals {
  aws_region = "us-east-1"
  project = "task5"
  lambda_role_arn = "arn:aws:iam::687078156188:role/task5-monitor-lambda"
  sns_topic_arn = "arn:aws:sns:us-east-1:687078156188:task2-monitoring-alerts"
  sites = [
  "https://example.com",
  "https://task5-check.invalid",
  "https://isopenkoandrii.pp.ua/health"
]
}