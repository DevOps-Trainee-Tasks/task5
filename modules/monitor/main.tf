data "archive_file" "function" {
  type = "zip"
  source_file = "${path.module}/lambda_function.py"
  output_path = "${path.module}/function.zip"
}

data "archive_file" "layer" {
  type = "zip"
  source_dir = "${path.module}/layer"
  output_path = "${path.module}/layer.zip"
}

resource "aws_lambda_layer_version" "requests" {
  layer_name = "${var.project}-requests"
  filename = data.archive_file.layer.output_path
  source_code_hash = data.archive_file.layer.output_base64sha256
  compatible_runtimes = ["python3.12"]
}

resource "aws_iam_role" "lambda" {
  name = "${var.project}-monitor-lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_lambda_function" "monitor" {
  function_name = "${var.project}-monitor"
  role = var.lambda_role_arn
  runtime = "python3.12"
  handler = "lambda_function.handler"
  filename = data.archive_file.function.output_path
  source_code_hash = data.archive_file.function.output_base64sha256
  layers = [aws_lambda_layer_version.requests.arn]

  environment {
  variables = {
    SITES = jsonencode(var.sites)
  }
}
}