# Cost Optimization Guide - Running React App on Kubernetes

Complete comparison of different deployment options, ranked by cost.

## Cost Comparison Table

| Option | Monthly Cost | Setup Complexity | Best For |
|--------|--------------|------------------|----------|
| **Local Minikube/Kind** | $0 | Easy | Development/Learning |
| **Lightsail Container** | $7-10 | Easiest | Simple apps, no K8s needed |
| **ECS Fargate** | $15-20 | Easy | Simple container apps |
| **EKS Fargate** | $25-30 | Medium | K8s required, serverless |
| **EKS Spot Instances** | $80-90 | Medium | Cost-conscious production |
| **EKS Standard (t3.medium)** | $150 | Medium | Standard production |
| **GKE Autopilot** | $20-25 | Easy | Google Cloud option |
| **DigitalOcean K8s** | $36 | Easy | Budget K8s cluster |

---

## 1. FREE Option: Local Development

### Minikube (Mac/Linux/Windows)

**Cost: $0/month** ⭐ FREE

```bash
# Install minikube
brew install minikube

# Start cluster
minikube start

# Build image and load into minikube
docker build -t react-hello-world .
minikube image load react-hello-world:latest

# Update k8s-deployment.yaml to use local image
# Change image to: react-hello-world:latest
# Change imagePullPolicy to: Never
# Remove Ingress (use NodePort or port-forward instead)

# Deploy
kubectl apply -f k8s-deployment.yaml

# Access app
kubectl port-forward service/react-hello-world-service 8080:80
# Visit: http://localhost:8080
```

**Pros:**
- Completely free
- No cloud costs
- Great for learning K8s
- Fast iteration

**Cons:**
- Only accessible on your machine
- Not suitable for production
- Requires your computer running

---

## 2. AWS Lightsail Container Service

**Cost: $7-10/month** ⭐ CHEAPEST AWS OPTION (Non-Kubernetes)

```bash
# Install Lightsail plugin
aws lightsail help

# Create container service
aws lightsail create-container-service \
  --service-name react-app \
  --power nano \
  --scale 1

# Build and push
docker build -t react-hello-world .
docker tag react-hello-world:latest react-hello-world:latest

# Push to Lightsail
aws lightsail push-container-image \
  --service-name react-app \
  --label react-hello-world \
  --image react-hello-world:latest

# Create deployment
cat > deployment.json <<EOF
{
  "containers": {
    "react-app": {
      "image": ":react-app.react-hello-world.latest",
      "ports": {
        "80": "HTTP"
      }
    }
  },
  "publicEndpoint": {
    "containerName": "react-app",
    "containerPort": 80,
    "healthCheck": {
      "path": "/"
    }
  }
}
EOF

aws lightsail create-container-service-deployment \
  --service-name react-app \
  --cli-input-json file://deployment.json
```

**Pros:**
- Very cheap ($7/month)
- Simple setup
- Managed service
- Automatic SSL

**Cons:**
- Not Kubernetes (if you specifically need K8s)
- Limited scaling options
- Fewer features than EKS

---

## 3. AWS ECS Fargate (Non-Kubernetes)

**Cost: $15-20/month** ⭐ CHEAP SERVERLESS

```bash
# Create ECS cluster
aws ecs create-cluster --cluster-name react-cluster

# Create task definition
cat > task-def.json <<EOF
{
  "family": "react-task",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "react-app",
      "image": "<account-id>.dkr.ecr.us-east-1.amazonaws.com/react-hello-world:latest",
      "portMappings": [{"containerPort": 80}]
    }
  ]
}
EOF

aws ecs register-task-definition --cli-input-json file://task-def.json

# Create service with ALB
# (Requires VPC, subnets, ALB setup - simplified here)
```

**Pros:**
- Cheap (~$15/month)
- Serverless (no EC2 management)
- Auto-scaling
- Integrated with AWS

**Cons:**
- Not Kubernetes
- More complex than Lightsail
- Requires ALB for public access

---

## 4. EKS with Fargate ⭐ CHEAPEST K8s ON AWS

**Cost: $25-30/month**

Use the script I created: [setup-eks-fargate.sh](setup-eks-fargate.sh)

```bash
# Edit the script with your IP
./setup-eks-fargate.sh
```

**Cost Breakdown:**
- EKS control plane: $73/month
- Fargate pods (0.25 vCPU, 0.5GB): ~$8/month for 1 pod
- ALB: $16/month
- **Total: ~$97/month** ❌ Wait, this is expensive!

**To reduce EKS costs below $100/month is difficult due to control plane.**

---

## 5. DigitalOcean Kubernetes ⭐ BEST BUDGET K8s

**Cost: $36/month** ⭐ CHEAPEST MANAGED K8s

```bash
# Install doctl
brew install doctl
doctl auth init

# Create cluster (no control plane fees!)
doctl kubernetes cluster create react-cluster \
  --region nyc1 \
  --node-pool "name=basic;size=s-1vcpu-2gb;count=1"

# Get kubeconfig
doctl kubernetes cluster kubeconfig save react-cluster

# Push to DigitalOcean container registry (free)
doctl registry login
docker tag react-hello-world:latest registry.digitalocean.com/your-registry/react-hello-world:latest
docker push registry.digitalocean.com/your-registry/react-hello-world:latest

# Deploy (same k8s-deployment.yaml)
kubectl apply -f k8s-deployment.yaml
```

**Cost Breakdown:**
- 1x Basic Droplet (1 vCPU, 2GB): $12/month
- Load Balancer: $12/month
- **Total: $24/month**

**Pros:**
- **No control plane fees** (unlike AWS EKS)
- Simple pricing
- Full Kubernetes
- Easy to use
- Free container registry
- Free bandwidth (1TB)

**Cons:**
- Not AWS (if you need AWS integration)
- Fewer features than EKS
- Smaller ecosystem

---

## 6. Google Cloud GKE Autopilot

**Cost: $20-25/month** ⭐ CHEAP SERVERLESS K8s

```bash
# Install gcloud
brew install google-cloud-sdk
gcloud init

# Create Autopilot cluster (serverless K8s)
gcloud container clusters create-auto react-cluster \
  --region=us-central1

# Get credentials
gcloud container clusters get-credentials react-cluster --region=us-central1

# Push to GCR
docker tag react-hello-world:latest gcr.io/your-project/react-hello-world:latest
docker push gcr.io/your-project/react-hello-world:latest

# Deploy
kubectl apply -f k8s-deployment.yaml
```

**Cost Breakdown:**
- GKE Autopilot: ~$3/month (control plane)
- Pod resources (0.25 vCPU, 0.5GB): ~$8/month
- Load Balancer: ~$10/month
- **Total: ~$21/month**

**Pros:**
- Cheapest serverless K8s
- No node management
- Auto-scaling
- Google Cloud integration

**Cons:**
- Not AWS
- Learning curve if new to GCP

---

## 7. AWS EKS with Spot Instances

**Cost: $80-90/month** (40% savings vs on-demand)

```bash
eksctl create cluster \
  --name react-spot-cluster \
  --region us-east-1 \
  --managed \
  --spot \
  --instance-types=t3.small,t3a.small \
  --nodes=1 \
  --nodes-min=1 \
  --nodes-max=2
```

**Cost Breakdown:**
- EKS control plane: $73/month
- 1x t3.small Spot (~70% discount): ~$5/month
- ALB: $16/month
- **Total: ~$94/month**

**Pros:**
- 40-70% cheaper than on-demand
- Still full EKS features
- Auto-scaling

**Cons:**
- Instances can be terminated
- Need graceful shutdown handling
- Not suitable for critical workloads

---

## 8. Reduce EKS Costs - Optimization Tips

### Use Smaller Instance Types

```bash
# Instead of t3.medium ($30/month), use t3.small ($15/month)
eksctl create cluster \
  --node-type t3.small \
  --nodes 1
```

### Use Single Node

```bash
# Reduce from 2-3 nodes to 1
eksctl create cluster \
  --nodes 1 \
  --nodes-min 1 \
  --nodes-max 1
```

### Schedule Cluster Shutdown

```bash
# Stop cluster at night (requires scripting)
# Save ~50% if running 12 hours/day instead of 24

# Scale nodes to 0
eksctl scale nodegroup --cluster=my-cluster --nodes=0 --name=ng-1

# Scale back up
eksctl scale nodegroup --cluster=my-cluster --nodes=1 --name=ng-1
```

### Use Network Load Balancer (Cheaper)

In [k8s-deployment.yaml](k8s-deployment.yaml), change Service type back to LoadBalancer:

```yaml
apiVersion: v1
kind: Service
spec:
  type: LoadBalancer  # NLB is cheaper than ALB
  annotations:
    service.beta.kubernetes.io/aws-load-balancer-type: "nlb"
```

**NLB Cost: ~$16/month vs ALB: ~$16/month** (similar, but NLB is simpler)

---

## Recommended Options by Use Case

### Learning Kubernetes
**Use: Minikube** (Free)
```bash
minikube start
```

### Simple App, Don't Need K8s
**Use: AWS Lightsail** ($7/month)
```bash
aws lightsail create-container-service --power nano
```

### Need Kubernetes, Budget-Conscious
**Use: DigitalOcean K8s** ($24/month)
```bash
doctl kubernetes cluster create react-cluster --node-pool "size=s-1vcpu-2gb;count=1"
```

### Need Kubernetes, Prefer Google Cloud
**Use: GKE Autopilot** ($21/month)
```bash
gcloud container clusters create-auto react-cluster
```

### Need AWS, Cost-Conscious
**Use: ECS Fargate** ($15-20/month) - Not K8s but cheapest AWS option
```bash
aws ecs create-cluster --cluster-name react-cluster
```

### Need EKS Specifically
**Use: EKS with t3.small Spot instances** ($90/month)
- Smallest viable EKS setup
- Hard to go below $90/month due to $73 control plane fee

---

## My Recommendation

For your React Hello World app:

### Option 1: DigitalOcean Kubernetes (~$24/month)
- Cheapest managed K8s
- No control plane fees
- Simple to use
- Full K8s features

### Option 2: GKE Autopilot (~$21/month)
- Serverless K8s
- No node management
- Cheapest overall for K8s

### Option 3: AWS Lightsail (~$7/month)
- If you don't specifically need Kubernetes
- Cheapest AWS option
- Very simple

### Option 4: Minikube (Free)
- If just for learning
- Run on your laptop

---

## Cost Comparison Script

I've created [setup-eks-fargate.sh](setup-eks-fargate.sh) for the cheapest AWS K8s option, but honestly:

**EKS is expensive for simple apps due to $73/month control plane fee.**

If you must use AWS + Kubernetes and minimize costs:
1. Use EKS with 1x t3.small Spot instance (~$90/month total)
2. Or use DigitalOcean K8s and integrate with AWS services (~$24/month)
3. Or use AWS ECS Fargate instead of EKS (~$15/month)

---

## Action Items

**If you want the absolute cheapest K8s solution:**

1. **For learning**: Use Minikube (free)
2. **For production**: Use DigitalOcean K8s ($24/month)
3. **If AWS required**: Use ECS Fargate ($15/month) or EKS Spot ($90/month)

Let me know which option you'd like, and I can create the deployment script for it!
