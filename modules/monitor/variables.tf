variable "project" {
  type = string
}

variable "lambda_role_arn" {
  type = string
}

variable "sites" {
  type = list(string)
}