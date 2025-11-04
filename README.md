# Node.js Application with New Relic Monitoring for AWS ECS

A production-ready Node.js application with New Relic APM monitoring, designed to run on AWS ECS using Fargate.

## Features

- **Express.js REST API** with health checks and sample endpoints
- **New Relic APM integration** for application performance monitoring
- **Docker containerization** with multi-stage builds and security best practices
- **AWS ECS Fargate deployment** with task and service definitions
- **Graceful shutdown** handling for SIGTERM and SIGINT signals
- **Health check endpoints** for ECS and load balancer integration
- **Security hardening** with Helmet.js and non-root user
- **Logging** with structured JSON format and CloudWatch integration

## Prerequisites

- Node.js 18+ and npm
- Docker
- AWS CLI configured with appropriate credentials
- New Relic account and license key
- jq (for deployment scripts)

## Project Structure

```
├── src/
│   └── index.js          # Main application file
├── ecs/
│   ├── task-definition.json
│   └── service-definition.json
├── scripts/
│   ├── deploy.sh         # Deployment script
│   └── setup-aws.sh      # AWS infrastructure setup
├── newrelic.js           # New Relic configuration
├── healthcheck.js        # Docker health check script
├── Dockerfile           # Container definition
├── docker-compose.yml   # Local development
└── package.json         # Dependencies and scripts
```

## Local Development

1. **Clone and install dependencies:**
   ```bash
   npm install
   ```

2. **Set up environment variables:**
   ```bash
   cp .env.example .env
   # Edit .env with your New Relic license key
   ```

3. **Run locally:**
   ```bash
   npm run dev
   ```

4. **Run with Docker:**
   ```bash
   docker-compose up --build
   ```

5. **Test the application:**
   ```bash
   curl http://localhost:3000/health
   curl http://localhost:3000/api/metrics
   ```

## New Relic Configuration

The application integrates with New Relic APM for monitoring:

- **APM Dashboard**: Application performance metrics
- **Distributed Tracing**: Request flow across services
- **Error Tracking**: Automatic error collection and alerts
- **Custom Metrics**: Business and infrastructure metrics

### Required Environment Variables

- `NEW_RELIC_LICENSE_KEY`: Your New Relic license key
- `NEW_RELIC_APP_NAME`: Application name in New Relic dashboard
- `NEW_RELIC_LOG_LEVEL`: Logging level (info, debug, etc.)

## AWS Deployment

### 1. Infrastructure Setup

Run the setup script to create AWS resources:

```bash
./scripts/setup-aws.sh
```

This creates:
- ECR repository for Docker images
- ECS cluster with Fargate capacity
- CloudWatch log group
- IAM roles for ECS tasks

### 2. Configure Secrets

Store your New Relic license key in AWS Secrets Manager:

```bash
aws secretsmanager create-secret \
    --name "newrelic-license-key" \
    --description "New Relic License Key for ECS App" \
    --secret-string "your-license-key-here"
```

### 3. Update Configuration

Edit the following files with your AWS account details:

- `ecs/task-definition.json`: Update account ID, region, and ARNs
- `ecs/service-definition.json`: Update subnet IDs, security groups, and load balancer ARN

### 4. Deploy Application

```bash
export AWS_REGION="us-east-1"
export ECR_REPOSITORY="node-nr-ecs-app"
export CLUSTER_NAME="node-nr-ecs-cluster"
export SERVICE_NAME="node-nr-ecs-app-service"

./scripts/deploy.sh
```

The deployment script:
1. Builds and pushes Docker image to ECR
2. Updates ECS task definition with new image
3. Updates ECS service to deploy new version
4. Waits for deployment to complete

## API Endpoints

- `GET /` - Basic application info
- `GET /health` - Health check endpoint
- `GET /api/metrics` - System metrics (memory, CPU, uptime)
- `POST /api/work` - Simulate workload for testing

## Monitoring and Observability

### New Relic Dashboards

The application automatically reports to New Relic:

- **Application Performance**: Response times, throughput, errors
- **Infrastructure**: CPU, memory, and container metrics
- **Distributed Tracing**: End-to-end request tracking
- **Error Analytics**: Detailed error analysis and stack traces

### CloudWatch Logs

Application logs are automatically sent to CloudWatch:
- Log group: `/ecs/node-nr-ecs-app`
- Structured JSON logging for easy querying
- Error and access logs separated by severity

### Health Checks

- **Docker health check**: Built into the container
- **ECS health check**: Monitors task health
- **Load balancer health check**: `/health` endpoint

## Scaling and Performance

### Auto Scaling

Configure ECS service auto scaling based on:
- CPU utilization
- Memory utilization
- Custom CloudWatch metrics
- Request count per target

### Performance Tuning

- **Memory**: Start with 512MB, adjust based on New Relic metrics
- **CPU**: Start with 256 CPU units (0.25 vCPU)
- **Connection pooling**: Implement for databases and external services
- **Caching**: Add Redis or ElastiCache for session/data caching

## Security Considerations

- **Non-root user**: Container runs as nodejs user
- **Security headers**: Helmet.js for HTTP security
- **Secrets management**: AWS Secrets Manager for sensitive data
- **Network security**: VPC with private subnets recommended
- **Image scanning**: ECR vulnerability scanning enabled

## Troubleshooting

### Common Issues

1. **Container fails to start**:
   - Check CloudWatch logs: `/ecs/node-nr-ecs-app`
   - Verify environment variables and secrets
   - Check New Relic license key validity

2. **Health check failures**:
   - Test health endpoint locally: `curl http://localhost:3000/health`
   - Check task definition health check configuration
   - Verify security group allows health check traffic

3. **New Relic data not appearing**:
   - Verify `NEW_RELIC_LICENSE_KEY` is set correctly
   - Check New Relic agent logs in CloudWatch
   - Ensure application is receiving traffic

### Debugging Commands

```bash
# Check ECS service status
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME

# View recent tasks
aws ecs list-tasks --cluster $CLUSTER_NAME --service-name $SERVICE_NAME

# Get task logs
aws logs get-log-events --log-group-name "/ecs/node-nr-ecs-app" --log-stream-name "ecs/node-nr-ecs-app/TASK_ID"

# Check ECR images
aws ecr describe-images --repository-name node-nr-ecs-app
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test locally with Docker
5. Submit a pull request

## License

MIT License - see LICENSE file for details