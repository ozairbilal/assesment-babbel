# Deployment Guide

This guide will help you deploy the URL shortener to AWS using Terraform.

## Prerequisites

1. **AWS Account** with appropriate permissions:
   - Lambda (create, update, delete functions)
   - API Gateway (create, manage APIs)
   - DynamoDB (create, manage tables)
   - IAM (create roles and policies)
   - CloudWatch (logs, metrics, alarms)
   - WAF (create, manage rules)

2. **Tools Installed**:
   - Terraform >= 1.5
   - Node.js >= 20.x
   - AWS CLI configured with credentials
   - Git

## Step-by-Step Deployment

### 1. Configure AWS Credentials

```bash
aws configure
# Enter your AWS Access Key ID
# Enter your AWS Secret Access Key
# Enter your default region (e.g., us-east-1)
```

### 2. Clone and Setup

```bash
git clone <your-repo-url>
cd url-shortener
npm install
```

### 3. Build Lambda Package

```bash
npm run build
npm run package
```

This creates `lambda.zip` in the root directory.

### 4. Configure Terraform Backend (Optional but Recommended)

Edit `terraform/environments/dev/main.tf` and uncomment the backend configuration:

```hcl
backend "s3" {
  bucket = "your-terraform-state-bucket"
  key    = "url-shortener/dev/terraform.tfstate"
  region = "us-east-1"
}
```

Create the S3 bucket first:

```bash
aws s3 mb s3://your-terraform-state-bucket
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled
```

### 5. Deploy to Dev Environment

```bash
cd terraform/environments/dev

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
vim terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply
```

Terraform will output:
- API Gateway URL
- API Key (sensitive - use `terraform output -raw api_key_value` to see it)
- DynamoDB table names
- CloudWatch dashboard URL

### 6. Test the Deployment

```bash
# Get API URL and Key
API_URL=$(terraform output -raw api_gateway_url)
API_KEY=$(terraform output -raw api_key_value)

# Create a short URL
curl -X POST "$API_URL/urls" \
  -H "x-api-key: $API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://www.example.com/very/long/url"
  }'

# Response will contain shortCode
# Test redirect (replace abc123 with actual shortCode)
curl -L "$API_URL/abc123"

# Get analytics
curl "$API_URL/urls/abc123/stats" \
  -H "x-api-key: $API_KEY"
```

### 7. Deploy to Production

```bash
cd terraform/environments/prod

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit with production values
vim terraform.tfvars

# Initialize Terraform
terraform init

# Review the plan carefully
terraform plan

# Apply (use with caution)
terraform apply
```

## CI/CD Deployment

### GitHub Actions Setup

1. **Create GitHub Secrets**:
   - Go to repository Settings → Secrets and variables → Actions
   - Add the following secrets:
     - `AWS_ACCESS_KEY_ID`
     - `AWS_SECRET_ACCESS_KEY`
     - `AWS_REGION` (default: us-east-1)

2. **Configure S3 Backend**:
   - Update backend configuration in both `dev` and `prod` main.tf files
   - Create S3 bucket for Terraform state

3. **Deployment Workflow**:

   **Dev Environment**:
   ```bash
   git checkout -b develop
   # Make changes
   git commit -am "Your changes"
   git push origin develop
   ```
   This automatically triggers deployment to dev.

   **Production Environment**:
   ```bash
   # Go to GitHub Actions
   # Select "Deploy to Production"
   # Click "Run workflow"
   # Type "deploy" in confirmation field
   # Click "Run workflow"
   ```

## Post-Deployment Tasks

### 1. Save API Key Securely

```bash
# Store in a secure location (e.g., 1Password, AWS Secrets Manager)
terraform output -raw api_key_value > api_key.txt
# Never commit this file!
```

### 2. Configure CloudWatch Alarms

By default, alarms are created but not subscribed. To receive notifications:

```bash
# Get SNS topic ARN
SNS_TOPIC=$(aws sns list-topics --query 'Topics[?contains(TopicArn, `url-shortener-alarms`)].TopicArn' --output text)

# Subscribe your email
aws sns subscribe \
  --topic-arn $SNS_TOPIC \
  --protocol email \
  --notification-endpoint your-email@example.com

# Confirm subscription via email
```

### 3. Set Up Custom Domain (Optional)

```bash
# Create Route53 hosted zone
aws route53 create-hosted-zone --name yourdomain.com --caller-reference $(date +%s)

# Create ACM certificate
aws acm request-certificate \
  --domain-name api.yourdomain.com \
  --validation-method DNS

# Update API Gateway custom domain
# (This requires additional Terraform configuration)
```

### 4. Monitor the Deployment

- **CloudWatch Dashboard**: Check the output for dashboard URL
- **CloudWatch Logs**: `/aws/lambda/dev-url-shortener-*`
- **X-Ray Traces**: Enable in API Gateway stage settings
- **WAF Metrics**: Check AWS WAF console

## Updating the Deployment

### Code Changes

```bash
# Update code
npm run build
npm run package

# Redeploy
cd terraform/environments/dev
terraform apply
```

### Infrastructure Changes

```bash
# Modify Terraform files
cd terraform/environments/dev

# Preview changes
terraform plan

# Apply changes
terraform apply
```

## Rollback

If something goes wrong:

```bash
# Rollback to previous state
terraform apply -target=module.lambda

# Or restore from backup
terraform state pull > backup.tfstate
terraform state push backup.tfstate
```

## Destroying Resources

**⚠️ WARNING: This will delete all data!**

```bash
cd terraform/environments/dev
terraform destroy
```

## Troubleshooting

### Issue: Lambda Permission Errors

```bash
# Check IAM role
aws iam get-role --role-name dev-url-shortener-lambda-role
```

### Issue: API Gateway 403 Forbidden

- Check if API key is correctly passed in `x-api-key` header
- Verify usage plan is associated with API key

### Issue: DynamoDB Throttling

- Increase provisioned capacity or switch to on-demand
- Check CloudWatch metrics for throttling events

### Issue: Terraform State Lock

```bash
# Force unlock (use with caution)
terraform force-unlock <lock-id>
```

## Cost Optimization

1. **Use Reserved Capacity** for predictable workloads
2. **Enable DynamoDB Auto Scaling** for variable traffic
3. **Set CloudWatch Log Retention** to appropriate value
4. **Use Lambda Reserved Concurrency** to limit costs

## Security Best Practices

1. **Rotate API Keys** regularly
2. **Enable CloudTrail** for audit logging
3. **Use AWS Secrets Manager** for sensitive data
4. **Implement least privilege** IAM policies
5. **Enable MFA** for production deployments
6. **Regular security audits** with AWS Security Hub

## Support

For issues or questions:
1. Check CloudWatch Logs
2. Review Terraform plan output
3. Consult README.md for architecture details
4. Create an issue in the repository

---

**Happy Deploying! 🚀**
