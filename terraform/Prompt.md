Done. Here's what was added:

**[terraform/lambda.tf](terraform/lambda.tf)**
- `archive_file` — zips `lambda_handler.py` + `service.py` at plan time; Terraform re-zips automatically when either file changes
- IAM role with `AWSLambdaBasicExecutionRole` (CloudWatch logs) + a least-privilege inline policy scoped to `s3:PutObject` on the `simple-service/*` prefix only
- `aws_lambda_function` on Python 3.12 with `S3_BUCKET` injected as an env var

**[terraform/api_gateway.tf](terraform/api_gateway.tf)**
- REST API → `/upload` resource → `POST` method with `api_key_required = true`
- Lambda proxy integration (`AWS_PROXY`) — passes the raw event straight to `lambda_handler.handler`
- `aws_lambda_permission` scoped to this API only
- Deployment with a `triggers` hash so a `terraform apply` after changing the API shape forces a redeploy
- `v1` stage, API key, usage plan, and the plan↔key association

**[terraform/outputs.tf](terraform/outputs.tf)** — adds `api_endpoint`, `lambda_function_name`, and `api_key` (marked `sensitive`)

To deploy and test:

```bash
cd terraform
terraform init   # picks up the new archive provider
terraform apply -var="bucket_name=my-unique-bucket"

# Retrieve the key (sensitive output needs -raw or -json)
terraform output -raw api_key

# Test
curl -X POST \
  -H "x-api-key: <key>" \
  -H "Content-Type: application/json" \
  -d '{"hello":"world"}' \
  $(terraform output -raw api_endpoint)
```