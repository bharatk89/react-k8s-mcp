#!/bin/bash

# Deployment script for React Hello World on AWS EKS
# This script automates the deployment process

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration - UPDATE THESE VALUES
AWS_REGION="us-east-1"
AWS_ACCOUNT_ID="<YOUR_AWS_ACCOUNT_ID>"
ECR_REPO_NAME="react-hello-world"
EKS_CLUSTER_NAME="<YOUR_EKS_CLUSTER_NAME>"
YOUR_IP_ADDRESS="<YOUR_IP_ADDRESS>"

echo -e "${GREEN}=== React Hello World Deployment Script ===${NC}\n"

# Step 1: Build the React app locally (optional verification)
echo -e "${YELLOW}Step 1: Building React app locally...${NC}"
npm run build
echo -e "${GREEN}✓ React app built successfully${NC}\n"

# Step 2: Authenticate with AWS ECR
echo -e "${YELLOW}Step 2: Authenticating with AWS ECR...${NC}"
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com
echo -e "${GREEN}✓ ECR authentication successful${NC}\n"

# Step 3: Create ECR repository (if it doesn't exist)
echo -e "${YELLOW}Step 3: Creating ECR repository...${NC}"
aws ecr describe-repositories --repository-names $ECR_REPO_NAME --region $AWS_REGION 2>/dev/null || \
aws ecr create-repository --repository-name $ECR_REPO_NAME --region $AWS_REGION
echo -e "${GREEN}✓ ECR repository ready${NC}\n"

# Step 4: Build Docker image
echo -e "${YELLOW}Step 4: Building Docker image...${NC}"
docker build -t $ECR_REPO_NAME .
echo -e "${GREEN}✓ Docker image built${NC}\n"

# Step 5: Tag Docker image
echo -e "${YELLOW}Step 5: Tagging Docker image...${NC}"
docker tag $ECR_REPO_NAME:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
echo -e "${GREEN}✓ Image tagged${NC}\n"

# Step 6: Push to ECR
echo -e "${YELLOW}Step 6: Pushing image to ECR...${NC}"
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
echo -e "${GREEN}✓ Image pushed to ECR${NC}\n"

# Step 7: Update kubeconfig for EKS
echo -e "${YELLOW}Step 7: Configuring kubectl for EKS cluster...${NC}"
aws eks update-kubeconfig --region $AWS_REGION --name $EKS_CLUSTER_NAME
echo -e "${GREEN}✓ kubectl configured${NC}\n"

# Step 8: Update k8s-deployment.yaml with actual values
echo -e "${YELLOW}Step 8: Updating Kubernetes deployment file...${NC}"
sed -i.bak "s|<your-ecr-repo>/react-hello-world:latest|$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest|g" k8s-deployment.yaml
sed -i.bak "s|<YOUR_IP_ADDRESS>|$YOUR_IP_ADDRESS|g" k8s-deployment.yaml
echo -e "${GREEN}✓ Deployment file updated${NC}\n"

# Step 9: Deploy to Kubernetes
echo -e "${YELLOW}Step 9: Deploying to Kubernetes...${NC}"
kubectl apply -f k8s-deployment.yaml
echo -e "${GREEN}✓ Kubernetes resources applied${NC}\n"

# Step 10: Wait for deployment to be ready
echo -e "${YELLOW}Step 10: Waiting for deployment to be ready...${NC}"
kubectl wait --for=condition=available --timeout=300s deployment/react-hello-world
echo -e "${GREEN}✓ Deployment is ready${NC}\n"

# Step 11: Get the Ingress URL
echo -e "${YELLOW}Step 11: Getting application URL...${NC}"
echo "Waiting for Ingress to get an address (this may take 2-3 minutes)..."
sleep 10
kubectl get ingress react-hello-world-ingress

echo -e "\n${GREEN}=== Deployment Complete! ===${NC}\n"
echo -e "To check the status of your deployment:"
echo -e "  ${YELLOW}kubectl get pods${NC}"
echo -e "  ${YELLOW}kubectl get services${NC}"
echo -e "  ${YELLOW}kubectl get ingress${NC}"
echo -e "\nTo get the application URL:"
echo -e "  ${YELLOW}kubectl get ingress react-hello-world-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'${NC}"
echo -e "\nTo view logs:"
echo -e "  ${YELLOW}kubectl logs -l app=react-hello-world --tail=50${NC}"
