# URL Shortener - AWS Serverless Architecture

A production-ready URL shortener built with TypeScript, AWS Lambda, API Gateway, DynamoDB, and Terraform.

## 🏗️ Architecture

```
┌─────────────┐
│   Client    │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────────────┐
│           AWS WAF (Rate Limiting)           │
└──────────────────┬──────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────┐
│         API Gateway (REST API)              │
│  - API Keys Authentication                  │
│  - Usage Plans & Throttling                 │
└──────────────────┬──────────────────────────┘
                   │
       ┌───────────┴───────────┐
       ▼                       ▼
┌─────────────┐         ┌─────────────┐
│   Lambda    │         │   Lambda    │
│  (Create)   │         │ (Redirect)  │
└──────┬──────┘         └──────┬──────┘
       │                       │
       ▼                       ▼
┌──────────────────────────────────────────┐
│            DynamoDB Tables               │
│  - urls_table (URL mappings)            │
│  - analytics_table (Click tracking)      │
└──────────────────────────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────┐
│   CloudWatch Logs, Metrics & Alarms     │
└──────────────────────────────────────────┘
```

## ✨ Features

- **Serverless Architecture**: Auto-scaling, pay-per-use
- **Simple Authentication**: API key-based access control
- **Detailed Analytics**: Track clicks with geo-location, user-agent, referrer
- **Malicious Traffic Protection**: AWS WAF with rate limiting
- **Multi-Environment**: Dev and Prod environments with Terraform
- **CI/CD Ready**: GitHub Actions workflows included
- **Monitoring**: CloudWatch dashboards, logs, and alarms

## 📋 Prerequisites

- AWS Account with appropriate permissions
- Terraform >= 1.5
- Node.js >= 20.x
- AWS CLI configured
- GitHub account (for CI/CD)

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd url-shortener
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Configure AWS Credentials

```bash
aws configure
```

### 4. Deploy to Dev Environment

```bash
cd terraform/environments/dev
terraform init
terraform plan
terraform apply
```

### 5. Get API Endpoint and Key

```bash
# API Gateway URL
terraform output api_gateway_url

# API Key (store securely)
terraform output api_key_value
```

## 📡 API Endpoints

### Create Short URL

```bash
curl -X POST https://{api-id}.execute-api.{region}.amazonaws.com/dev/urls \
  -H "x-api-key: YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com/very/long/url",
    "customCode": "mycode" // optional
  }'

# Response
{
  "shortCode": "abc123",
  "shortUrl": "https://{api-id}.execute-api.{region}.amazonaws.com/dev/abc123",
  "originalUrl": "https://example.com/very/long/url",
  "createdAt": "2026-03-23T10:00:00Z"
}
```

### Redirect (No Auth Required)

```bash
curl -L https://{api-id}.execute-api.{region}.amazonaws.com/dev/abc123
# Redirects to original URL
```

### Get Analytics

```bash
curl https://{api-id}.execute-api.{region}.amazonaws.com/dev/urls/abc123/stats \
  -H "x-api-key: YOUR_API_KEY"

# Response
{
  "shortCode": "abc123",
  "originalUrl": "https://example.com/very/long/url",
  "totalClicks": 42,
  "createdAt": "2026-03-23T10:00:00Z",
  "recentClicks": [
    {
      "timestamp": "2026-03-23T11:30:00Z",
      "country": "US",
      "city": "New York",
      "referer": "https://twitter.com",
      "userAgent": "Mozilla/5.0..."
    }
  ]
}
```

### Delete Short URL

```bash
curl -X DELETE https://{api-id}.execute-api.{region}.amazonaws.com/dev/urls/abc123 \
  -H "x-api-key: YOUR_API_KEY"

# Response
{
  "message": "Short URL deleted successfully"
}
```

## 🌍 Multi-Environment Setup

### Development Environment

```bash
cd terraform/environments/dev
terraform workspace select dev || terraform workspace new dev
terraform apply -var-file="terraform.tfvars"
```

### Production Environment

```bash
cd terraform/environments/prod
terraform workspace select prod || terraform workspace new prod
terraform apply -var-file="terraform.tfvars"
```

## 🔒 Security Features

### 1. AWS WAF
- Rate limiting: 1000 requests per 5 minutes per IP (configurable)
- Blocks common attack patterns (SQL injection, XSS)
- Geo-blocking capability (optional)

### 2. API Gateway
- Throttling: Burst and steady-state limits
- Usage plans with quotas
- API key rotation support

### 3. Input Validation
- URL format validation
- Short code length limits (4-20 characters)
- Sanitization of user inputs

### 4. IAM
- Least privilege Lambda execution roles
- Separate roles per function
- Resource-based policies

## 📊 Monitoring & Observability

### CloudWatch Dashboards

The infrastructure creates dashboards for:
- API request rates
- Lambda invocations and errors
- DynamoDB throttling and capacity
- WAF blocked requests

### Alarms

Configured alarms for:
- Lambda error rate > 5%
- API Gateway 5xx errors
- DynamoDB throttling events
- WAF rate limit breaches

### Logs

All Lambda functions log to CloudWatch with structured JSON:

```json
{
  "level": "info",
  "timestamp": "2026-03-23T10:00:00Z",
  "message": "Short URL created",
  "shortCode": "abc123",
  "userId": "user-123"
}
```

## 🔧 CI/CD Pipeline

### GitHub Actions Workflows

1. **Deploy to Dev** (`deploy-dev.yml`)
   - Triggers on push to `develop` branch
   - Runs tests
   - Terraform plan & apply
   - Deploys Lambda code

2. **Deploy to Staging** (`deploy-staging.yml`)
   - Triggers on push to `main` branch
   - Similar to dev workflow

3. **Deploy to Production** (`deploy-prod.yml`)
   - Manual trigger with approval
   - Includes smoke tests
   - Rollback capability

### Required GitHub Secrets

```
AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION
TERRAFORM_STATE_BUCKET
```

## 💰 Cost Estimation

### Development Environment (~$2-5/month)
- Lambda: Free tier (1M requests)
- DynamoDB: $1-2 (on-demand)
- API Gateway: Free tier
- CloudWatch: $1-2
- WAF: $5 (base) + $1 per rule

### Production (Traffic Dependent)

**Low Traffic (100K requests/month):**
- Lambda: $0.20
- DynamoDB: $2-5
- API Gateway: $0.35
- WAF: $6
- **Total: ~$10-15/month**

**High Traffic (10M requests/month):**
- Lambda: $20
- DynamoDB: $50-100
- API Gateway: $35
- WAF: $6
- **Total: ~$110-160/month**

## 📈 Scaling Considerations

### Current Architecture Supports:
- **Lambda**: Up to 1000 concurrent executions (can be increased)
- **DynamoDB**: Unlimited throughput with on-demand pricing
- **API Gateway**: 10,000 requests/second (regional)

### Future Enhancements:

1. **Add CloudFront CDN**
   - Cache redirects at edge locations
   - Reduce latency globally
   - Offload traffic from API Gateway

2. **ElastiCache for Hot URLs**
   - Cache frequently accessed URLs
   - Reduce DynamoDB reads
   - Sub-millisecond latency

3. **Lambda@Edge**
   - Process redirects at CloudFront edge
   - Ultra-low latency worldwide

4. **DynamoDB Global Tables**
   - Multi-region active-active setup
   - Disaster recovery

## 🛠️ Development

### Run Tests

```bash
npm test
```

### Build Lambda Package

```bash
npm run build
cd dist && zip -r ../lambda.zip .
```

### Local Development

```bash
# Using SAM CLI
sam local start-api

# Or serverless-offline
npm run dev
```

## 🐛 Troubleshooting

### Issue: "API Key Invalid"

Check that the API key is correctly passed in the header:
```bash
-H "x-api-key: YOUR_ACTUAL_KEY"
```

### Issue: "429 Too Many Requests"

You've hit rate limits. Wait or increase throttling in `terraform.tfvars`:
```hcl
api_throttle_rate = 1000
```

### Issue: "Lambda Timeout"

Increase timeout in Lambda module:
```hcl
timeout = 30  # seconds
```

### Issue: DynamoDB Throttling

Switch to on-demand pricing or increase provisioned capacity.

## 🎯 Design Decisions & Trade-offs

### 1. Serverless vs Containers
**Chosen: Serverless (Lambda)**
- ✅ No server management
- ✅ Auto-scaling
- ✅ Pay-per-use
- ❌ Cold starts (~100-500ms)
- ❌ 15-minute execution limit

### 2. DynamoDB vs RDS
**Chosen: DynamoDB**
- ✅ Fully managed
- ✅ Single-digit millisecond latency
- ✅ Auto-scaling
- ❌ Limited query patterns
- ❌ No complex joins

### 3. REST API vs GraphQL
**Chosen: REST API**
- ✅ Simple, well-understood
- ✅ Easier caching
- ✅ Better for redirects
- ❌ Over-fetching data

### 4. API Keys vs OAuth2
**Chosen: API Keys**
- ✅ Simple implementation
- ✅ No external dependencies
- ❌ Less secure than OAuth2
- ❌ Manual key rotation

### 5. Real-time Analytics vs Batch
**Chosen: Real-time with DynamoDB Streams**
- ✅ Immediate insights
- ✅ No ETL complexity
- ❌ Higher write costs
- ❌ Storage costs grow over time

## 📚 Technology Stack

| Component | Technology | Version |
|-----------|-----------|---------|
| Language | TypeScript | 5.x |
| Runtime | Node.js | 20.x |
| Compute | AWS Lambda | - |
| API | API Gateway | REST API |
| Database | DynamoDB | - |
| Security | AWS WAF | v2 |
| IaC | Terraform | 1.5+ |
| CI/CD | GitHub Actions | - |
| Monitoring | CloudWatch | - |

## 🤝 Contributing

This is a technical assignment project. For production use, consider:

1. Adding integration tests
2. Implementing cache layer (ElastiCache)
3. Adding custom domain with Route53
4. Implementing OAuth2 authentication
5. Adding web UI dashboard
6. Setting up distributed tracing with X-Ray
7. Implementing URL expiration policies
8. Adding abuse detection ML models

## 📄 License

MIT License - Feel free to use for your own projects!

## 📞 Contact

Created for Trusted Shops technical assignment.

---

**Built with ❤️ using TypeScript, Terraform, and AWS**
