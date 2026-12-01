variable "project" {
  type = string
}

variable "sites" {
  type = list(string)
}

variable "sns_topic_arn" {
  type = string
}

variable "lambda_arn" {
  type = string
}

variable "lambda_name" {
  type = string
}