#!/bin/bash

# Complete EKS Setup and Deployment Script
# This script creates an EKS cluster and deploys the React Hello World app

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration - UPDATE THESE VALUES
AWS_REGION="us-east-1"
EKS_CLUSTER_NAME="react-hello-world-cluster"
NODE_TYPE="t3.medium"
NODE_COUNT=2
ECR_REPO_NAME="react-hello-world"
YOUR_IP_ADDRESS="<YOUR_IP_ADDRESS>"  # Run: curl ifconfig.me

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  React Hello World - Complete EKS Deployment      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}\n"

# Get AWS Account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo -e "AWS Account ID: ${GREEN}$AWS_ACCOUNT_ID${NC}"
echo -e "AWS Region: ${GREEN}$AWS_REGION${NC}"
echo -e "EKS Cluster: ${GREEN}$EKS_CLUSTER_NAME${NC}\n"

# Confirm before proceeding
read -p "This will create AWS resources that incur costs. Continue? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
    echo "Deployment cancelled."
    exit 0
fi

# ============================================================================
# STEP 1: Create EKS Cluster
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 1: Creating EKS Cluster (this takes ~15-20 minutes)${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Check if cluster already exists
if aws eks describe-cluster --name $EKS_CLUSTER_NAME --region $AWS_REGION 2>/dev/null; then
    echo -e "${GREEN}✓ EKS cluster '$EKS_CLUSTER_NAME' already exists${NC}"
else
    echo "Creating EKS cluster with eksctl..."
    eksctl create cluster \
        --name $EKS_CLUSTER_NAME \
        --region $AWS_REGION \
        --nodegroup-name standard-workers \
        --node-type $NODE_TYPE \
        --nodes $NODE_COUNT \
        --nodes-min 1 \
        --nodes-max 4 \
        --managed \
        --with-oidc

    echo -e "${GREEN}✓ EKS cluster created successfully${NC}"
fi

# ============================================================================
# STEP 2: Configure kubectl
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 2: Configuring kubectl${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

aws eks update-kubeconfig --region $AWS_REGION --name $EKS_CLUSTER_NAME
kubectl get nodes
echo -e "${GREEN}✓ kubectl configured successfully${NC}"

# ============================================================================
# STEP 3: Install AWS Load Balancer Controller
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 3: Installing AWS Load Balancer Controller${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Check if ALB controller already exists
if kubectl get deployment -n kube-system aws-load-balancer-controller 2>/dev/null; then
    echo -e "${GREEN}✓ AWS Load Balancer Controller already installed${NC}"
else
    # Download IAM policy
    echo "Downloading IAM policy..."
    curl -s -o iam-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.7.0/docs/install/iam_policy.json

    # Create IAM policy (ignore if already exists)
    echo "Creating IAM policy..."
    aws iam create-policy \
        --policy-name AWSLoadBalancerControllerIAMPolicy \
        --policy-document file://iam-policy.json 2>/dev/null || echo "Policy already exists, continuing..."

    # Create service account
    echo "Creating IAM service account..."
    eksctl create iamserviceaccount \
        --cluster=$EKS_CLUSTER_NAME \
        --namespace=kube-system \
        --name=aws-load-balancer-controller \
        --attach-policy-arn=arn:aws:iam::$AWS_ACCOUNT_ID:policy/AWSLoadBalancerControllerIAMPolicy \
        --override-existing-serviceaccounts \
        --region $AWS_REGION \
        --approve

    # Install ALB controller with Helm
    echo "Installing AWS Load Balancer Controller..."
    helm repo add eks https://aws.github.io/eks-charts
    helm repo update

    helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
        -n kube-system \
        --set clusterName=$EKS_CLUSTER_NAME \
        --set serviceAccount.create=false \
        --set serviceAccount.name=aws-load-balancer-controller

    # Wait for controller to be ready
    echo "Waiting for controller to be ready..."
    kubectl wait --for=condition=available --timeout=300s \
        deployment/aws-load-balancer-controller -n kube-system

    echo -e "${GREEN}✓ AWS Load Balancer Controller installed${NC}"
fi

# ============================================================================
# STEP 4: Create ECR Repository and Push Docker Image
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 4: Building and Pushing Docker Image${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Authenticate with ECR
echo "Authenticating with ECR..."
aws ecr get-login-password --region $AWS_REGION | \
    docker login --username AWS --password-stdin \
    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Create ECR repository (if it doesn't exist)
echo "Creating ECR repository..."
aws ecr describe-repositories --repository-names $ECR_REPO_NAME --region $AWS_REGION 2>/dev/null || \
aws ecr create-repository --repository-name $ECR_REPO_NAME --region $AWS_REGION

# Build Docker image
echo "Building Docker image..."
docker build -t $ECR_REPO_NAME .

# Tag image
echo "Tagging image..."
docker tag $ECR_REPO_NAME:latest \
    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest

# Push to ECR
echo "Pushing image to ECR..."
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest

echo -e "${GREEN}✓ Docker image pushed to ECR${NC}"

# ============================================================================
# STEP 5: Update Kubernetes Deployment File
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 5: Updating Kubernetes Configuration${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Create a temporary copy
cp k8s-deployment.yaml k8s-deployment-temp.yaml

# Update image URL
sed -i.bak "s|<your-ecr-repo>/react-hello-world:latest|$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest|g" k8s-deployment-temp.yaml

# Update IP address
if [ "$YOUR_IP_ADDRESS" != "<YOUR_IP_ADDRESS>" ]; then
    sed -i.bak "s|<YOUR_IP_ADDRESS>|$YOUR_IP_ADDRESS|g" k8s-deployment-temp.yaml
    echo -e "${GREEN}✓ IP address updated to: $YOUR_IP_ADDRESS${NC}"
else
    echo -e "${RED}⚠ WARNING: Please set YOUR_IP_ADDRESS in the script${NC}"
    echo -e "${YELLOW}Get your IP with: curl ifconfig.me${NC}"
    read -p "Enter your IP address now: " ip_input
    sed -i.bak "s|<YOUR_IP_ADDRESS>|$ip_input|g" k8s-deployment-temp.yaml
    echo -e "${GREEN}✓ IP address updated to: $ip_input${NC}"
fi

# ============================================================================
# STEP 6: Deploy to Kubernetes
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 6: Deploying Application to Kubernetes${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

kubectl apply -f k8s-deployment-temp.yaml

echo "Waiting for deployment to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/react-hello-world

echo -e "${GREEN}✓ Application deployed successfully${NC}"

# ============================================================================
# STEP 7: Display Results
# ============================================================================
echo -e "\n${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}Step 7: Deployment Summary${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

echo -e "${GREEN}Pods:${NC}"
kubectl get pods -l app=react-hello-world

echo -e "\n${GREEN}Service:${NC}"
kubectl get service react-hello-world-service

echo -e "\n${GREEN}Ingress:${NC}"
kubectl get ingress react-hello-world-ingress

echo -e "\n${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Deployment Complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"

echo -e "${YELLOW}Waiting for Load Balancer to be provisioned (2-3 minutes)...${NC}"
echo "This may take a few minutes. You can check status with:"
echo -e "${BLUE}kubectl get ingress react-hello-world-ingress --watch${NC}\n"

# Wait and try to get the URL
sleep 30
for i in {1..20}; do
    ALB_URL=$(kubectl get ingress react-hello-world-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null)
    if [ ! -z "$ALB_URL" ]; then
        echo -e "\n${GREEN}✓ Application URL: ${NC}http://$ALB_URL"
        echo -e "${GREEN}✓ Access is restricted to your IP address${NC}\n"
        break
    fi
    echo "Waiting for Load Balancer... ($i/20)"
    sleep 15
done

# Cleanup temp files
rm -f k8s-deployment-temp.yaml k8s-deployment-temp.yaml.bak iam-policy.json

# Final instructions
echo -e "${YELLOW}═══════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Useful Commands:${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════════${NC}"
echo -e "\n${BLUE}Check application status:${NC}"
echo "  kubectl get pods -l app=react-hello-world"
echo "  kubectl logs -l app=react-hello-world --tail=50"
echo ""
echo -e "${BLUE}Get application URL:${NC}"
echo "  kubectl get ingress react-hello-world-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
echo ""
echo -e "${BLUE}Update application:${NC}"
echo "  kubectl rollout restart deployment/react-hello-world"
echo ""
echo -e "${BLUE}Delete everything:${NC}"
echo "  kubectl delete -f k8s-deployment.yaml"
echo "  eksctl delete cluster --name $EKS_CLUSTER_NAME --region $AWS_REGION"
echo ""
echo -e "${RED}Remember: Running resources incur AWS costs!${NC}"
echo -e "${RED}Delete the cluster when done: eksctl delete cluster --name $EKS_CLUSTER_NAME${NC}\n"
