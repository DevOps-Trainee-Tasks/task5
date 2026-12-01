# Task 5: Website Availability Monitoring

This project checks a list of websites every five minutes. An AWS Lambda function uses Python 3.12 and the `requests` library to check for HTTP 200. Terraform deploys the function, a separate `requests` layer, the schedule, and CloudWatch alarms.

## How it works

- `locals.tf` contains the URLs, AWS Region, and ARNs of existing resources.
- `modules/monitor` packages the Lambda function and the `requests` layer. For each URL, the function returns the HTTP status and publishes `SiteFailure = 0` for HTTP 200 or `1` for any other result.
- `modules/cloudwatch` schedules the function and creates alarms for each URL. An existing SNS topic sends the emails.

| Alarm | Notification |
| --- | --- |
| Three failed five-minute checks | Site unavailable |
| Six failed five-minute checks | Site still unavailable |
| First alarm returns to OK | Site restored |
| Lambda execution error | Function failed |

The second site alert is expected around 30 minutes after failures begin; AWS scheduling and alarm evaluation do not guarantee an exact delivery time.
New alarms may also send an initial OK email before any outage; this is a state transition, not a recovery.

## Prerequisites

- An existing S3 bucket for the Terraform backend in `backend.tf`.
- An existing Lambda execution role referenced by `lambda_role_arn` in `locals.tf`, with `cloudwatch:PutMetricData` permission.
- An existing SNS topic referenced by `sns_topic_arn` in `locals.tf`, with a confirmed email subscription.
- AWS CLI credentials and Terraform for local deployment.

Edit `sites` in `locals.tf` to choose the monitored URLs. The `.invalid` URL currently in that list is an intentional failure for testing; replace it when testing is finished. Terraform manages the Lambda environment variables, so changes made directly in the AWS console are replaced by the next apply.

## Deploy locally

Build the layer for the Lambda Linux x86_64 runtime, then deploy:

```bash
rm -rf modules/monitor/layer/python
python3 -m pip install requests==2.34.2 --platform manylinux2014_x86_64 --python-version 3.12 --implementation cp --only-binary=:all: --no-compile -t modules/monitor/layer/python
find modules/monitor/layer/python -exec touch -t 202001010000 {} +
terraform init
terraform plan
terraform apply
```

Test all configured sites with an empty event:

```bash
aws lambda invoke --region us-east-1 --function-name task5-monitor --payload '{}' --cli-binary-format raw-in-base64-out /tmp/task5-result.json
cat /tmp/task5-result.json
```

The response contains `url`, `status`, and `available` for each site. A connection error appears in `status` and sets `available` to `false`.

## GitHub Actions

`terraform-plan.yml` runs for pull requests from branches in this repository. It builds the layer, runs `terraform plan`, and uploads the saved plan. When it succeeds, `terraform-apply.yml` waits for approval in the `terraform-apply` GitHub Environment and then applies that saved plan.

Configure the repository variable `AWS_ROLE_ARN` with the ARN of the AWS OIDC role. Its trust policy must allow these task5 subjects:

```text
repo:DevOps-Trainee-Tasks@345319113/task5@1479175655:pull_request
repo:DevOps-Trainee-Tasks@345319113/task5@1479175655:environment:terraform-apply
```

Create the `terraform-apply` Environment in GitHub Settings and enable **Required reviewers**. The apply workflow must exist on the repository's default branch. The same AWS role is used for plan and apply: GitHub approval gates the apply job, but the role's AWS permissions are also available to the plan job.
