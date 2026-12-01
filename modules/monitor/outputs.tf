output "lambda_arn" {
  value = aws_lambda_function.monitor.arn
}

output "lambda_name" {
  value = aws_lambda_function.monitor.function_name
}