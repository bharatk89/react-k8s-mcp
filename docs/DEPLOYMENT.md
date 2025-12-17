# React Hello World - AWS EKS Deployment Guide

Complete guide to deploy this React application on AWS EKS with IP-restricted access.

## Prerequisites

Before starting, ensure you have:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```

3. **Docker** installed and running
   ```bash
   docker --version
   ```

4. **kubectl** installed
   ```bash
   kubectl version --client
   ```

5. **helm** installed (for AWS Load Balancer Controller)
   ```bash
   helm version
   ```

6. **eksctl** installed (optional, for creating EKS cluster)
   ```bash
   eksctl version
   ```

## Step-by-Step Deployment

### Option A: Automated Deployment (Recommended)

1. **Edit the deployment script** [deploy.sh](deploy.sh) and update these variables:
   ```bash
   AWS_REGION="us-east-1"
   AWS_ACCOUNT_ID="123456789012"
   EKS_CLUSTER_NAME="my-eks-cluster"
   YOUR_IP_ADDRESS="203.0.113.45"  # Get your IP: curl ifconfig.me
   ```

2. **Run the deployment script**:
   ```bash
   ./deploy.sh
   ```

   The script will:
   - Build your React app
   - Authenticate with ECR
   - Create ECR repository
   - Build and push Docker image
   - Configure kubectl
   - Deploy to Kubernetes
   - Set up IP restrictions

3. **Get your application URL**:
   ```bash
   kubectl get ingress react-hello-world-ingress
   ```

---

### Option B: Manual Deployment

#### 1. Create EKS Cluster (if you don't have one)

```bash
eksctl create cluster \
  --name my-eks-cluster \
  --region us-east-1 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 3 \
  --managed
```

This takes about 15-20 minutes.

#### 2. Install AWS Load Balancer Controller

```bash
# Create IAM OIDC provider
eksctl utils associate-iam-oidc-provider \
  --region us-east-1 \
  --cluster my-eks-cluster \
  --approve

# Create IAM policy
curl -o iam-policy.json https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/v2.7.0/docs/install/iam_policy.json

aws iam create-policy \
  --policy-name AWSLoadBalancerControllerIAMPolicy \
  --policy-document file://iam-policy.json

# Create service account
eksctl create iamserviceaccount \
  --cluster=my-eks-cluster \
  --namespace=kube-system \
  --name=aws-load-balancer-controller \
  --attach-policy-arn=arn:aws:iam::<AWS_ACCOUNT_ID>:policy/AWSLoadBalancerControllerIAMPolicy \
  --override-existing-serviceaccounts \
  --region us-east-1 \
  --approve

# Install the controller
helm repo add eks https://aws.github.io/eks-charts
helm repo update

helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=my-eks-cluster \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
```

#### 3. Build and Push Docker Image

```bash
# Get your IP address
curl ifconfig.me

# Set variables
export AWS_REGION=us-east-1
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
export ECR_REPO_NAME=react-hello-world

# Authenticate with ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Create ECR repository
aws ecr create-repository --repository-name $ECR_REPO_NAME --region $AWS_REGION

# Build Docker image
docker build -t $ECR_REPO_NAME .

# Tag image
docker tag $ECR_REPO_NAME:latest \
  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest

# Push to ECR
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
```

#### 4. Update Kubernetes Configuration

Edit [k8s-deployment.yaml](k8s-deployment.yaml):

1. Replace `<your-ecr-repo>/react-hello-world:latest` with:
   ```
   123456789012.dkr.ecr.us-east-1.amazonaws.com/react-hello-world:latest
   ```

2. Replace `<YOUR_IP_ADDRESS>` with your actual IP (line 51):
   ```yaml
   alb.ingress.kubernetes.io/inbound-cidrs: 203.0.113.45/32
   ```

#### 5. Deploy to Kubernetes

```bash
# Configure kubectl
aws eks update-kubeconfig --region us-east-1 --name my-eks-cluster

# Deploy
kubectl apply -f k8s-deployment.yaml

# Verify deployment
kubectl get pods
kubectl get services
kubectl get ingress
```

## Verification

### Check Deployment Status

```bash
# Check pods
kubectl get pods -l app=react-hello-world

# Check deployment
kubectl get deployment react-hello-world

# Check service
kubectl get service react-hello-world-service

# Check ingress
kubectl get ingress react-hello-world-ingress
```

### View Logs

```bash
# View logs from all pods
kubectl logs -l app=react-hello-world --tail=50

# Follow logs in real-time
kubectl logs -l app=react-hello-world -f
```

### Get Application URL

```bash
# Get the ALB hostname
kubectl get ingress react-hello-world-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

Visit the URL in your browser - you should see "Hello World"!

## Troubleshooting

### Pods not starting

```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

### Ingress not getting an address

```bash
# Check load balancer controller logs
kubectl logs -n kube-system -l app.kubernetes.io/name=aws-load-balancer-controller

# Verify ingress class exists
kubectl get ingressclass
```

### Cannot access application

1. Verify your IP is correct:
   ```bash
   curl ifconfig.me
   ```

2. Update the ingress with correct IP:
   ```bash
   kubectl edit ingress react-hello-world-ingress
   ```

3. Check security groups on the ALB in AWS Console

## Updating the Application

### Update React Code

1. Make changes to your React app
2. Rebuild and push:
   ```bash
   docker build -t $ECR_REPO_NAME .
   docker tag $ECR_REPO_NAME:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
   docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO_NAME:latest
   ```

3. Restart deployment:
   ```bash
   kubectl rollout restart deployment react-hello-world
   ```

### Update IP Whitelist

```bash
# Edit the ingress
kubectl edit ingress react-hello-world-ingress

# Or update the YAML and reapply
kubectl apply -f k8s-deployment.yaml
```

## Cleanup

To remove all resources:

```bash
# Delete Kubernetes resources
kubectl delete -f k8s-deployment.yaml

# Delete ECR repository
aws ecr delete-repository --repository-name react-hello-world --force --region us-east-1

# Delete EKS cluster (if needed)
eksctl delete cluster --name my-eks-cluster --region us-east-1
```

## Cost Considerations

Running resources on AWS incurs costs:
- **EKS Cluster**: ~$0.10/hour (~$73/month)
- **EC2 Nodes**: Depends on instance type (t3.medium ~$0.0416/hour per node)
- **Application Load Balancer**: ~$0.0225/hour + data processed (~$16/month)

Remember to delete resources when not in use!

## File Structure

```
.
├── src/
│   ├── App.jsx              # React component
│   └── ...
├── Dockerfile               # Docker build configuration
├── .dockerignore           # Files to exclude from Docker build
├── k8s-deployment.yaml     # Kubernetes manifests
├── deploy.sh               # Automated deployment script
├── package.json            # Node dependencies
└── DEPLOYMENT.md           # This file
```

## Security Notes

- The Ingress uses IP whitelisting to restrict access
- Only traffic from your specified IP can access the application
- SSL/TLS is not configured by default (see next section for HTTPS)
- Consider using AWS Secrets Manager for sensitive data

## Adding HTTPS (Optional)

To enable HTTPS with SSL certificate:

1. Request a certificate in AWS Certificate Manager
2. Add annotation to Ingress:
   ```yaml
   alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:...
   alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
   alb.ingress.kubernetes.io/ssl-redirect: '443'
   ```
