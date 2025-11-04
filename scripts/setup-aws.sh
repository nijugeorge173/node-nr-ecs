#!/bin/bash

# AWS Infrastructure Setup Script
set -e

# Configuration
AWS_REGION=${AWS_REGION:-"us-east-1"}
ECR_REPOSITORY=${ECR_REPOSITORY:-"node-nr-ecs-app"}
CLUSTER_NAME=${CLUSTER_NAME:-"node-nr-ecs-cluster"}

echo "Setting up AWS infrastructure..."

# Get AWS account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "AWS Account ID: $AWS_ACCOUNT_ID"

# Create ECR repository
echo "Creating ECR repository..."
aws ecr create-repository \
    --repository-name $ECR_REPOSITORY \
    --region $AWS_REGION \
    --image-scanning-configuration scanOnPush=true \
    --encryption-configuration encryptionType=AES256 \
    || echo "ECR repository may already exist"

# Create ECS cluster
echo "Creating ECS cluster..."
aws ecs create-cluster \
    --cluster-name $CLUSTER_NAME \
    --capacity-providers FARGATE \
    --default-capacity-provider-strategy capacityProvider=FARGATE,weight=1 \
    --region $AWS_REGION \
    || echo "ECS cluster may already exist"

# Create CloudWatch log group
echo "Creating CloudWatch log group..."
aws logs create-log-group \
    --log-group-name "/ecs/$ECR_REPOSITORY" \
    --region $AWS_REGION \
    || echo "Log group may already exist"

# Create execution role (if it doesn't exist)
echo "Checking for ECS execution role..."
aws iam get-role --role-name ecsTaskExecutionRole &>/dev/null || {
    echo "Creating ECS execution role..."
    aws iam create-role \
        --role-name ecsTaskExecutionRole \
        --assume-role-policy-document '{
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Effect": "Allow",
                    "Principal": {
                        "Service": "ecs-tasks.amazonaws.com"
                    },
                    "Action": "sts:AssumeRole"
                }
            ]
        }'

    aws iam attach-role-policy \
        --role-name ecsTaskExecutionRole \
        --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy
}

# Create task role (if it doesn't exist)
echo "Checking for ECS task role..."
aws iam get-role --role-name ecsTaskRole &>/dev/null || {
    echo "Creating ECS task role..."
    aws iam create-role \
        --role-name ecsTaskRole \
        --assume-role-policy-document '{
            "Version": "2012-10-17",
            "Statement": [
                {
                    "Effect": "Allow",
                    "Principal": {
                        "Service": "ecs-tasks.amazonaws.com"
                    },
                    "Action": "sts:AssumeRole"
                }
            ]
        }'
}

echo "AWS infrastructure setup completed!"
echo ""
echo "Next steps:"
echo "1. Create a New Relic license key secret in AWS Secrets Manager"
echo "2. Update the task definition with your specific ARNs and region"
echo "3. Create a VPC, subnets, and security groups if needed"
echo "4. Set up an Application Load Balancer if needed"
echo "5. Run the deploy script to deploy your application"