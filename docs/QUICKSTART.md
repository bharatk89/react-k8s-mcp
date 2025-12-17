# Quick Start Guide - EKS Deployment

Complete end-to-end deployment of React Hello World on AWS EKS in one command.

## Prerequisites

Install these tools before running the deployment:

```bash
# AWS CLI
brew install awscli
aws configure

# eksctl (EKS cluster management)
brew install eksctl

# kubectl (Kubernetes CLI)
brew install kubectl

# Helm (Kubernetes package manager)
brew install helm

# Docker
# Download from https://www.docker.com/products/docker-desktop
```

## Complete Deployment (From Zero to Deployed)

### Step 1: Get Your IP Address

```bash
curl ifconfig.me
```

Copy this IP address.

### Step 2: Edit Configuration

Open [setup-eks-and-deploy.sh](setup-eks-and-deploy.sh) and update:

```bash
AWS_REGION="us-east-1"                      # Your preferred region
EKS_CLUSTER_NAME="react-hello-world-cluster" # Your cluster name
YOUR_IP_ADDRESS="203.0.113.45"              # Your IP from Step 1
```

### Step 3: Run the Deployment Script

```bash
./setup-eks-and-deploy.sh
```

**This will:**
1. ✓ Create an EKS cluster (~15-20 minutes)
2. ✓ Install AWS Load Balancer Controller
3. ✓ Build and push Docker image to ECR
4. ✓ Deploy your React app with 3 replicas
5. ✓ Create an Application Load Balancer
6. ✓ Restrict access to your IP only

### Step 4: Access Your Application

After the script completes, get your URL:

```bash
kubectl get ingress react-hello-world-ingress
```

Look for the `ADDRESS` column - that's your application URL.

Visit `http://<your-alb-url>` in your browser to see "Hello World"!

---

## If You Already Have an EKS Cluster

Use the simpler deployment script:

```bash
# Edit deploy.sh first with your cluster name and IP
./deploy.sh
```

---

## Quick Commands Reference

### Check Status

```bash
# Pods
kubectl get pods -l app=react-hello-world

# Service
kubectl get svc react-hello-world-service

# Ingress (includes URL)
kubectl get ingress
```

### View Logs

```bash
# View logs
kubectl logs -l app=react-hello-world --tail=50

# Stream logs in real-time
kubectl logs -l app=react-hello-world -f
```

### Get Application URL

```bash
kubectl get ingress react-hello-world-ingress \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

### Update Application

After changing React code:

```bash
# Rebuild and push
docker build -t react-hello-world .
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
docker tag react-hello-world:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/react-hello-world:latest
docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/react-hello-world:latest

# Restart pods to pull new image
kubectl rollout restart deployment/react-hello-world
```

### Scale Application

```bash
# Scale to 5 replicas
kubectl scale deployment react-hello-world --replicas=5

# Scale to 1 replica
kubectl scale deployment react-hello-world --replicas=1
```

### Update IP Whitelist

```bash
# Edit the ingress
kubectl edit ingress react-hello-world-ingress

# Find this line and update your IP:
# alb.ingress.kubernetes.io/inbound-cidrs: 203.0.113.45/32
```

---

## Cleanup (Delete Everything)

**Important:** This deletes all resources and stops AWS charges.

```bash
# Delete Kubernetes resources
kubectl delete -f k8s-deployment.yaml

# Delete ECR repository
aws ecr delete-repository \
  --repository-name react-hello-world \
  --force \
  --region us-east-1

# Delete EKS cluster (takes ~10 minutes)
eksctl delete cluster \
  --name react-hello-world-cluster \
  --region us-east-1
```

---

## Troubleshooting

### Script Fails During Cluster Creation

Check if cluster already exists:
```bash
eksctl get cluster --region us-east-1
```

Delete and retry:
```bash
eksctl delete cluster --name react-hello-world-cluster --region us-east-1
./setup-eks-and-deploy.sh
```

### Can't Access Application (403 Forbidden)

Your IP might have changed:
```bash
# Get current IP
curl ifconfig.me

# Update ingress
kubectl edit ingress react-hello-world-ingress
# Update the inbound-cidrs annotation with your new IP
```

### Pods Not Starting

```bash
# Check pod status
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>

# Common issue: Image pull errors
# Solution: Verify ECR image URL in deployment
kubectl get deployment react-hello-world -o yaml | grep image:
```

### Ingress Not Getting Address

```bash
# Check ALB controller is running
kubectl get pods -n kube-system | grep aws-load-balancer-controller

# Check controller logs
kubectl logs -n kube-system \
  -l app.kubernetes.io/name=aws-load-balancer-controller \
  --tail=50
```

### Docker Build Fails

```bash
# Ensure you're in the project directory
cd /Users/bharatkpkbk/icode/claude_projects/first_react_k8

# Verify Dockerfile exists
ls -la Dockerfile

# Try building manually
docker build -t react-hello-world .
```

---

## Cost Estimate

Running this setup on AWS:

- **EKS Control Plane**: $0.10/hour (~$73/month)
- **EC2 Nodes (2x t3.medium)**: $0.0832/hour (~$60/month)
- **Application Load Balancer**: $0.0225/hour + data (~$16/month)

**Total: ~$150/month**

**To minimize costs:**
- Use t3.small or t3.micro nodes
- Reduce to 1 node
- Delete when not in use

---

## Architecture Overview

```
Internet
    ↓
Application Load Balancer (ALB)
    ↓ (IP restricted)
Kubernetes Ingress
    ↓
Kubernetes Service (ClusterIP)
    ↓
3x React App Pods (Deployment)
    ↓
Docker Containers (Nginx + React)
```

---

## Security Notes

- ✓ Ingress restricted to your IP only
- ✓ Service is ClusterIP (not exposed externally)
- ✓ Using managed node groups (AWS handles security patches)
- ⚠ No HTTPS/SSL by default (see DEPLOYMENT.md for SSL setup)
- ⚠ No network policies configured
- ⚠ No pod security policies

---

## Next Steps

### Add HTTPS

1. Request SSL certificate in AWS Certificate Manager
2. Update ingress annotations in [k8s-deployment.yaml](k8s-deployment.yaml):
   ```yaml
   alb.ingress.kubernetes.io/certificate-arn: arn:aws:acm:region:account:certificate/xxx
   alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
   alb.ingress.kubernetes.io/ssl-redirect: '443'
   ```

### Add Custom Domain

1. Create Route53 hosted zone
2. Add CNAME record pointing to ALB hostname
3. Update ingress with host rule

### Add Monitoring

```bash
# Install metrics server
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# View resource usage
kubectl top nodes
kubectl top pods
```

### CI/CD Integration

Consider setting up GitHub Actions or AWS CodePipeline to automatically:
1. Build Docker image on code push
2. Push to ECR
3. Update Kubernetes deployment

---

## Support

For issues:
1. Check [DEPLOYMENT.md](DEPLOYMENT.md) for detailed troubleshooting
2. Review AWS CloudWatch logs
3. Check Kubernetes events: `kubectl get events --sort-by='.lastTimestamp'`

## Files in This Project

- [setup-eks-and-deploy.sh](setup-eks-and-deploy.sh) - Complete setup (cluster + app)
- [deploy.sh](deploy.sh) - Deploy to existing cluster
- [k8s-deployment.yaml](k8s-deployment.yaml) - Kubernetes manifests
- [Dockerfile](Dockerfile) - Container build instructions
- [DEPLOYMENT.md](DEPLOYMENT.md) - Detailed manual guide
- [QUICKSTART.md](QUICKSTART.md) - This file
