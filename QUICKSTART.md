# Quick Start Guide

Get your Node.js application with New Relic monitoring running on AWS ECS in minutes.

## Prerequisites Checklist

- [ ] AWS CLI installed and configured
- [ ] Docker installed and running
- [ ] New Relic account with license key
- [ ] Node.js 18+ installed

## 5-Minute Setup

### 1. Environment Setup (1 minute)

```bash
# Clone or create the project
cd node-nr-ecs

# Install dependencies
npm install

# Set up environment
cp .env.example .env
# Edit .env and add your New Relic license key
```

### 2. Test Locally (1 minute)

```bash
# Run with Docker
docker-compose up --build

# Test endpoints (in another terminal)
curl http://localhost:3000/health
curl http://localhost:3000/api/metrics
```

### 3. AWS Infrastructure Setup (2 minutes)

```bash
# Set your AWS region
export AWS_REGION="us-east-1"

# Create AWS resources
./scripts/setup-aws.sh

# Store New Relic license key in Secrets Manager
aws secretsmanager create-secret \
    --name "newrelic-license-key" \
    --description "New Relic License Key" \
    --secret-string "YOUR_LICENSE_KEY_HERE"
```

### 4. Configure ECS (1 minute)

Edit `ecs/task-definition.json` and replace:
- `YOUR_ACCOUNT_ID` with your AWS account ID
- `YOUR_REGION` with your AWS region

```bash
# Get your AWS account ID
aws sts get-caller-identity --query Account --output text
```

## Deploy to ECS

```bash
# Deploy the application
./scripts/deploy.sh
```

That's it! Your application is now running on ECS with New Relic monitoring.

## Verify Deployment

1. **Check ECS Service:**
   ```bash
   aws ecs describe-services --cluster node-nr-ecs-cluster --services node-nr-ecs-app-service
   ```

2. **View Logs:**
   ```bash
   aws logs tail /ecs/node-nr-ecs-app --follow
   ```

3. **Test Application:**
   Get the public IP from ECS console and test:
   ```bash
   curl http://YOUR_PUBLIC_IP:3000/health
   ```

4. **Check New Relic:**
   - Log into New Relic
   - Navigate to APM & Services
   - Find your application: "Node NR ECS App"

## Next Steps

- Set up Application Load Balancer for production traffic
- Configure auto scaling policies
- Set up New Relic alerts and dashboards
- Add custom metrics and business logic

## Need Help?

Check the main README.md for detailed documentation and troubleshooting guides.