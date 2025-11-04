#!/bin/bash

# AWS ECS Deployment Script
set -e

# Configuration
AWS_REGION=${AWS_REGION:-"us-east-1"}
ECR_REPOSITORY=${ECR_REPOSITORY:-"node-nr-ecs-app"}
CLUSTER_NAME=${CLUSTER_NAME:-"default"}
SERVICE_NAME=${SERVICE_NAME:-"node-nr-ecs-app-service"}
TASK_FAMILY=${TASK_FAMILY:-"node-nr-ecs-app"}

echo "Starting deployment process..."

# Get AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID: $AWS_ACCOUNT_ID"

# ECR repository URI
ECR_URI="$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPOSITORY"

# Authenticate Docker to ECR
echo "Authenticating Docker to ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $ECR_URI

# Build Docker image
echo "Building Docker image..."
docker build -t $ECR_REPOSITORY .

# Tag image for ECR
docker tag $ECR_REPOSITORY:latest $ECR_URI:latest

# Get git commit hash for versioning
GIT_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
docker tag $ECR_REPOSITORY:latest $ECR_URI:$GIT_COMMIT

echo "Pushing Docker image to ECR..."
docker push $ECR_URI:latest
docker push $ECR_URI:$GIT_COMMIT

# Update task definition with new image
echo "Updating ECS task definition..."
TASK_DEFINITION=$(aws ecs describe-task-definition --task-definition $TASK_FAMILY --query taskDefinition)

# Create new task definition with updated image
NEW_TASK_DEFINITION=$(echo $TASK_DEFINITION | jq --arg IMAGE "$ECR_URI:$GIT_COMMIT" '.containerDefinitions[0].image = $IMAGE' | jq 'del(.taskDefinitionArn) | del(.revision) | del(.status) | del(.requiresAttributes) | del(.placementConstraints) | del(.compatibilities) | del(.registeredAt) | del(.registeredBy)')

# Register new task definition
NEW_TASK_DEF_ARN=$(echo $NEW_TASK_DEFINITION | aws ecs register-task-definition --cli-input-json file:///dev/stdin --query 'taskDefinition.taskDefinitionArn' --output text)

echo "New task definition registered: $NEW_TASK_DEF_ARN"

# Update ECS service
echo "Updating ECS service..."
aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --task-definition $NEW_TASK_DEF_ARN

# Wait for deployment to complete
echo "Waiting for deployment to complete..."
aws ecs wait services-stable --cluster $CLUSTER_NAME --services $SERVICE_NAME

echo "Deployment completed successfully!"

# Get service status
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --query 'services[0].{ServiceName:serviceName,Status:status,TaskDefinition:taskDefinition,DesiredCount:desiredCount,RunningCount:runningCount}'