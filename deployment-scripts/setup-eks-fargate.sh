#!/bin/bash

# Cheapest EKS Setup - Using Fargate (No EC2 nodes)
# Cost: ~$25-30/month (vs ~$150/month with EC2 nodes)

set -e

# Configuration
AWS_REGION="us-east-1"
EKS_CLUSTER_NAME="react-fargate-cluster"
ECR_REPO_NAME="react-hello-world"
YOUR_IP_ADDRESS="<YOUR_IP_ADDRESS>"

echo "Creating EKS cluster with Fargate (cheapest option)..."
echo "Cost estimate: ~$25-30/month"

# Create EKS cluster with Fargate profile
eksctl create cluster \
  --name $EKS_CLUSTER_NAME \
  --region $AWS_REGION \
  --fargate

echo "Cluster created. Configuring kubectl..."
aws eks update-kubeconfig --region $AWS_REGION --name $EKS_CLUSTER_NAME

# Create Fargate profile for your app namespace
eksctl create fargateprofile \
  --cluster $EKS_CLUSTER_NAME \
  --name app-profile \
  --namespace default \
  --region $AWS_REGION

# Install AWS Load Balancer Controller (required for Fargate)
echo "Installing AWS Load Balancer Controller..."

# Download IAM policy
curl -s -o iam-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.7.0/docs/install/iam_policy.json

AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create IAM policy
aws iam create-policy \
  --policy-name AWSLoadBalancerControllerIAMPolicy \
  --policy-document file://iam-policy.json 2>/dev/null || echo "Policy exists"

# Create service account
eksctl create iamserviceaccount \
  --cluster=$EKS_CLUSTER_NAME \
  --namespace=kube-system \
  --name=aws-load-balancer-controller \
  --attach-policy-arn=arn:aws:iam::$AWS_ACCOUNT_ID:policy/AWSLoadBalancerControllerIAMPolicy \
  --override-existing-serviceaccounts \
  --region $AWS_REGION \
  --approve

# Install controller
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=$EKS_CLUSTER_NAME \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set region=$AWS_REGION \
  --set vpcId=$(aws eks describe-cluster --name $EKS_CLUSTER_NAME --region $AWS_REGION --query "cluster.resourcesVpcConfig.vpcId" --output text)

# Build and push Docker image
echo "Building Docker image..."
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

aws ecr create-repository --repository-name $ECR_REPO_NAME --region $AWS_REGION 2>/dev/null || echo "Repo exists"

docker build -t $ECR_REPO_NAME .
docker tag $ECR_REPO_NAME:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest

# Update deployment file
cp k8s-deployment.yaml k8s-deployment-fargate.yaml
sed -i.bak "s|<your-ecr-repo>/react-hello-world:latest|$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest|g" k8s-deployment-fargate.yaml
sed -i.bak "s|<YOUR_IP_ADDRESS>|$YOUR_IP_ADDRESS|g" k8s-deployment-fargate.yaml

# Reduce replicas to 1 for cost savings
sed -i.bak "s|replicas: 3|replicas: 1|g" k8s-deployment-fargate.yaml

# Deploy
kubectl apply -f k8s-deployment-fargate.yaml

echo "Deployment complete!"
echo "Cost: ~$25-30/month (EKS control plane + Fargate + ALB)"
echo ""
echo "Get your URL:"
echo "kubectl get ingress react-hello-world-ingress"
