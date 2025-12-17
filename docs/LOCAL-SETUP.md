# Local Kubernetes Setup Guide

Perfect for learning and development - **100% FREE!**

## Quick Start

### One Command Setup

```bash
./setup-local-k8s.sh
```

That's it! The script will:
1. ✓ Install Minikube and kubectl (if needed)
2. ✓ Start a local Kubernetes cluster
3. ✓ Build your React app Docker image
4. ✓ Deploy to local Kubernetes
5. ✓ Make it accessible on your machine

---

## Access Your Application

After running the script, you have 3 ways to access your app:

### Method 1: Minikube Service (Easiest)
```bash
minikube service react-hello-world-service
```
This automatically opens your browser!

### Method 2: Direct URL
```bash
# Get Minikube IP
minikube ip

# Visit in browser
# http://<minikube-ip>:30080
# Example: http://192.168.49.2:30080
```

### Method 3: Port Forward (Localhost)
```bash
kubectl port-forward service/react-hello-world-service 8080:80
```
Then visit: **http://localhost:8080**

---

## Daily Workflow

### Starting Your Work Session

```bash
# Start Minikube (if stopped)
minikube start

# Access your app
minikube service react-hello-world-service
```

### Making Code Changes

1. **Edit your React code** in [src/App.jsx](src/App.jsx)

2. **Rebuild and redeploy:**
   ```bash
   # Method A: Run the setup script again
   ./setup-local-k8s.sh

   # Method B: Manual rebuild
   eval $(minikube docker-env)
   docker build -t react-hello-world:latest .
   kubectl rollout restart deployment/react-hello-world
   ```

3. **Refresh your browser** to see changes

### Ending Your Work Session

```bash
# Stop Minikube (saves state)
minikube stop

# Or completely delete cluster
minikube delete
```

---

## Useful Commands

### Check Cluster Status
```bash
# Cluster status
minikube status

# Node information
kubectl get nodes

# All resources
kubectl get all
```

### View Your Application
```bash
# List pods
kubectl get pods

# Detailed pod info
kubectl describe pod <pod-name>

# View logs
kubectl logs -l app=react-hello-world

# Follow logs in real-time
kubectl logs -l app=react-hello-world -f
```

### Kubernetes Dashboard
```bash
# Open web-based dashboard
minikube dashboard
```

This gives you a visual interface to:
- View all resources
- Check logs
- Edit configurations
- Monitor resource usage

### Scale Your Application
```bash
# Scale to 3 replicas
kubectl scale deployment react-hello-world --replicas=3

# Scale to 1 replica
kubectl scale deployment react-hello-world --replicas=1

# Check replica status
kubectl get pods
```

### Execute Commands in Pods
```bash
# Get shell access to a pod
kubectl exec -it <pod-name> -- /bin/sh

# Run a command in a pod
kubectl exec <pod-name> -- ls /usr/share/nginx/html
```

### Update Resources
```bash
# Edit deployment live
kubectl edit deployment react-hello-world

# Apply changes from YAML
kubectl apply -f k8s-deployment-local.yaml

# Delete resources
kubectl delete -f k8s-deployment-local.yaml
```

---

## Learning Kubernetes

### Practice Scenarios

#### 1. Simulate Pod Failure
```bash
# Delete a pod (Kubernetes will auto-recreate it)
kubectl delete pod <pod-name>

# Watch it recreate
kubectl get pods --watch
```

#### 2. View Resource Usage
```bash
# Enable metrics server
minikube addons enable metrics-server

# Wait a minute, then view usage
kubectl top nodes
kubectl top pods
```

#### 3. Environment Variables
Edit [k8s-deployment-local.yaml](k8s-deployment-local.yaml) and add:
```yaml
containers:
- name: react-app
  env:
  - name: ENVIRONMENT
    value: "development"
```

#### 4. ConfigMaps and Secrets
```bash
# Create a ConfigMap
kubectl create configmap app-config --from-literal=api.url=http://localhost:3000

# Create a Secret
kubectl create secret generic app-secret --from-literal=password=mysecret

# View them
kubectl get configmaps
kubectl get secrets
```

#### 5. Rolling Updates
```bash
# Update image (simulate new version)
kubectl set image deployment/react-hello-world react-app=react-hello-world:v2

# Watch rollout
kubectl rollout status deployment/react-hello-world

# Rollback if needed
kubectl rollout undo deployment/react-hello-world
```

---

## Troubleshooting

### Minikube Won't Start
```bash
# Delete and recreate
minikube delete
minikube start

# Or specify driver
minikube start --driver=docker
# Other drivers: hyperkit, virtualbox, vmware
```

### Pods Not Running
```bash
# Check pod status
kubectl get pods

# See why pod failed
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

### Image Not Found
```bash
# Make sure you're using Minikube's Docker daemon
eval $(minikube docker-env)

# Rebuild image
docker build -t react-hello-world:latest .

# Verify image exists
docker images | grep react-hello-world

# Ensure imagePullPolicy is Never in deployment
```

### Can't Access Application
```bash
# Check service
kubectl get service react-hello-world-service

# Get Minikube IP
minikube ip

# Check node port
kubectl get service react-hello-world-service -o jsonpath='{.spec.ports[0].nodePort}'

# Use minikube service command
minikube service react-hello-world-service --url
```

### Out of Memory
```bash
# Increase Minikube memory
minikube stop
minikube delete
minikube start --memory=4096 --cpus=2
```

---

## Advanced Local Development

### Enable Ingress (Optional)
```bash
# Enable ingress addon
minikube addons enable ingress

# Create ingress resource
cat > ingress-local.yaml <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: react-ingress
spec:
  rules:
  - host: react.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: react-hello-world-service
            port:
              number: 80
EOF

kubectl apply -f ingress-local.yaml

# Add to /etc/hosts
echo "$(minikube ip) react.local" | sudo tee -a /etc/hosts

# Access at: http://react.local
```

### Use Multiple Nodes
```bash
minikube start --nodes=3
```

### Enable Auto-Reload with Skaffold
```bash
# Install Skaffold
brew install skaffold

# Create skaffold.yaml
cat > skaffold.yaml <<EOF
apiVersion: skaffold/v4beta6
kind: Config
build:
  artifacts:
  - image: react-hello-world
    docker:
      dockerfile: Dockerfile
deploy:
  kubectl:
    manifests:
    - k8s-deployment-local.yaml
EOF

# Auto-rebuild on file changes
skaffold dev
```

---

## Comparison: Local vs Cloud

| Feature | Local (Minikube) | Cloud (EKS/GKE) |
|---------|------------------|-----------------|
| **Cost** | $0 | $90-150/month |
| **Setup Time** | 2 minutes | 15-20 minutes |
| **Performance** | Limited by laptop | High performance |
| **Accessibility** | Only your machine | Internet accessible |
| **Learning** | Perfect! | Same K8s concepts |
| **Production Ready** | No | Yes |

---

## When to Move to Cloud

You should move to cloud Kubernetes when:

1. ✓ You've learned K8s basics locally
2. ✓ You need internet-accessible application
3. ✓ You need high availability (multiple nodes)
4. ✓ You need production-grade infrastructure
5. ✓ Your team needs to access the app

For now, **stick with Minikube** - it's perfect for learning and development!

---

## Resource Cleanup

### Temporary Cleanup (Keep Cluster)
```bash
# Delete deployment only
kubectl delete -f k8s-deployment-local.yaml

# Stop cluster (save state)
minikube stop
```

### Full Cleanup (Delete Everything)
```bash
# Delete entire cluster
minikube delete

# Remove Docker images (optional)
docker system prune -a
```

---

## Next Steps

1. ✓ **Learn kubectl** - Master the command-line tool
2. ✓ **Experiment** - Try different configurations
3. ✓ **Add features** - Database, ConfigMaps, Secrets
4. ✓ **Read docs** - https://kubernetes.io/docs/tutorials/
5. ✓ **Practice** - Build more complex apps

When you're comfortable with local K8s, you can:
- Deploy to cloud with the same YAML files
- Use [setup-eks-and-deploy.sh](setup-eks-and-deploy.sh) for AWS
- Use DigitalOcean K8s for cheap cloud option

---

## Quick Reference

```bash
# Start everything
./setup-local-k8s.sh

# Access app
minikube service react-hello-world-service

# View dashboard
minikube dashboard

# Check status
kubectl get all

# View logs
kubectl logs -l app=react-hello-world -f

# Stop cluster
minikube stop

# Delete cluster
minikube delete
```

Happy learning! 🚀
