#!/bin/bash

# Local Kubernetes Setup with Minikube
# Perfect for learning and development - 100% FREE!

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Local Kubernetes Setup (Minikube)                ║${NC}"
echo -e "${BLUE}║  Cost: $0/month - Perfect for Learning!           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}\n"

# Check if minikube is installed
if ! command -v minikube &> /dev/null; then
    echo -e "${YELLOW}Installing Minikube...${NC}"
    brew install minikube
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo -e "${YELLOW}Installing kubectl...${NC}"
    brew install kubectl
fi

echo -e "${GREEN}✓ Tools installed${NC}\n"

# Start Minikube
echo -e "${YELLOW}Starting Minikube cluster...${NC}"
minikube start --driver=docker

echo -e "${GREEN}✓ Minikube cluster started${NC}\n"

# Build Docker image and load into Minikube
echo -e "${YELLOW}Building React app Docker image...${NC}"
eval $(minikube docker-env)
docker build -t react-hello-world:latest .

echo -e "${GREEN}✓ Docker image built and loaded into Minikube${NC}\n"

# Create local version of deployment (without Ingress complexity)
echo -e "${YELLOW}Creating local Kubernetes deployment...${NC}"

cat > k8s-deployment-local.yaml <<EOF
apiVersion: apps/v1
kind: Deployment
metadata:
  name: react-hello-world
  labels:
    app: react-hello-world
spec:
  replicas: 2
  selector:
    matchLabels:
      app: react-hello-world
  template:
    metadata:
      labels:
        app: react-hello-world
    spec:
      containers:
      - name: react-app
        image: react-hello-world:latest
        imagePullPolicy: Never
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "200m"
---
apiVersion: v1
kind: Service
metadata:
  name: react-hello-world-service
spec:
  type: NodePort
  selector:
    app: react-hello-world
  ports:
    - protocol: TCP
      port: 80
      targetPort: 80
      nodePort: 30080
EOF

# Deploy to Kubernetes
kubectl apply -f k8s-deployment-local.yaml

echo -e "${GREEN}✓ Application deployed${NC}\n"

# Wait for pods to be ready
echo -e "${YELLOW}Waiting for pods to be ready...${NC}"
kubectl wait --for=condition=ready pod -l app=react-hello-world --timeout=120s

echo -e "${GREEN}✓ Pods are ready${NC}\n"

# Get Minikube IP
MINIKUBE_IP=$(minikube ip)

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Deployment Complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"

echo -e "${GREEN}Access your application:${NC}"
echo -e "  🌐 http://${MINIKUBE_IP}:30080"
echo -e "  🌐 http://localhost:30080 ${YELLOW}(if using minikube tunnel)${NC}\n"

echo -e "${YELLOW}Quick Access (Opens in browser):${NC}"
echo -e "  minikube service react-hello-world-service\n"

echo -e "${YELLOW}Alternative - Port Forward:${NC}"
echo -e "  kubectl port-forward service/react-hello-world-service 8080:80"
echo -e "  Then visit: http://localhost:8080\n"

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Useful Commands:${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"

echo -e "${GREEN}View Kubernetes Dashboard:${NC}"
echo -e "  minikube dashboard\n"

echo -e "${GREEN}Check pods:${NC}"
echo -e "  kubectl get pods\n"

echo -e "${GREEN}View logs:${NC}"
echo -e "  kubectl logs -l app=react-hello-world --tail=50\n"

echo -e "${GREEN}Scale replicas:${NC}"
echo -e "  kubectl scale deployment react-hello-world --replicas=3\n"

echo -e "${GREEN}Stop Minikube (when done):${NC}"
echo -e "  minikube stop\n"

echo -e "${GREEN}Delete Minikube cluster:${NC}"
echo -e "  minikube delete\n"

echo -e "${GREEN}Restart after code changes:${NC}"
echo -e "  ./setup-local-k8s.sh\n"

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}\n"

# Automatically open in browser
read -p "Open application in browser now? (y/n): " open_browser
if [ "$open_browser" = "y" ]; then
    minikube service react-hello-world-service
fi
