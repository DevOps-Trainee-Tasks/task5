module "monitor" {
  source = "./modules/monitor"
  project = local.project
  lambda_role_arn = local.lambda_role_arn
  sites = local.sites
}