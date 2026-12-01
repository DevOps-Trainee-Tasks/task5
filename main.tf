module "monitor" {
  source = "./modules/monitor"
  project = local.project
  lambda_role_arn = local.lambda_role_arn
  sites = local.sites
}

module "cloudwatch" {
  source = "./modules/cloudwatch"
  project = local.project
  sites = local.sites
  sns_topic_arn = local.sns_topic_arn
  lambda_arn = module.monitor.lambda_arn
  lambda_name = module.monitor.lambda_name
}