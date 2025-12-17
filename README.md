# React Hello World - Kubernetes & MCP Projects

A collection of projects for learning React, Docker, Kubernetes, and MCP (Model Context Protocol) servers.

## 📁 Project Structure

```
first_react_k8/
├── src/                        # React application source code
├── mcp-dynamodb/              # MCP server for AWS DynamoDB
├── kubernetes/                # Kubernetes deployment manifests
├── deployment-scripts/        # Automated deployment scripts
├── docs/                      # Documentation
├── Dockerfile                 # Docker build configuration
└── package.json              # Node.js dependencies
```

---

## 🚀 Quick Start

### 1. React App (Local Development)

Run the React app locally:

```bash
npm install
npm run dev
```

Visit: http://localhost:5173

---

### 2. Local Kubernetes (Free - Recommended for Learning)

Deploy to local Kubernetes with Minikube:

```bash
./deployment-scripts/setup-local-k8s.sh
```

**Cost: $0** - Perfect for learning!

See: [docs/LOCAL-SETUP.md](docs/LOCAL-SETUP.md)

---

### 3. AWS EKS Deployment

Deploy to AWS EKS (production):

```bash
# Edit script first to set your AWS region and IP
./deployment-scripts/setup-eks-and-deploy.sh
```

**Cost: ~$90-150/month**

See: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)

---

### 4. DynamoDB MCP Server

Use AWS DynamoDB through Claude:

```bash
cd mcp-dynamodb
./setup.sh
```

See: [mcp-dynamodb/README.md](mcp-dynamodb/README.md)

---

## 📚 Projects Included

### 1. React Hello World App

A simple React application that displays "Hello World".

**Files:**
- [src/App.jsx](src/App.jsx) - Main React component
- [package.json](package.json) - Dependencies
- [Dockerfile](Dockerfile) - Container build instructions

**Commands:**
```bash
npm install          # Install dependencies
npm run dev          # Run development server
npm run build        # Build for production
```

---

### 2. Kubernetes Deployment

Kubernetes manifests for deploying the React app with IP restrictions.

**Files:**
- [kubernetes/k8s-deployment.yaml](kubernetes/k8s-deployment.yaml) - Deployment, Service, Ingress

**Features:**
- 3 replica pods for high availability
- ClusterIP service
- Ingress with IP whitelisting
- Resource limits (CPU/Memory)

**Deploy:**
```bash
kubectl apply -f kubernetes/k8s-deployment.yaml
```

---

### 3. Deployment Scripts

Automated scripts for different deployment scenarios.

**Scripts:**

| Script | Purpose | Cost | Time |
|--------|---------|------|------|
| [setup-local-k8s.sh](deployment-scripts/setup-local-k8s.sh) | Local Minikube setup | Free | 2 min |
| [setup-eks-and-deploy.sh](deployment-scripts/setup-eks-and-deploy.sh) | Full EKS cluster + app | $150/mo | 20 min |
| [setup-eks-fargate.sh](deployment-scripts/setup-eks-fargate.sh) | EKS with Fargate | $90/mo | 20 min |
| [deploy.sh](deployment-scripts/deploy.sh) | Deploy to existing cluster | - | 5 min |

---

### 4. MCP Server for DynamoDB

Model Context Protocol server that lets Claude interact with AWS DynamoDB.

**Location:** [mcp-dynamodb/](mcp-dynamodb/)

**Features:**
- Scan tables
- Query with conditions
- Get/Put/Delete items
- Update items
- Batch operations

**Setup:**
```bash
cd mcp-dynamodb
npm install
./setup.sh
```

**Usage:**
After configuring in Claude Desktop, ask:
- "Scan the users table"
- "Get user with ID 123"
- "Add a new user to the table"

---

## 📖 Documentation

### General Guides

- **[docs/QUICKSTART.md](docs/QUICKSTART.md)** - Quick reference for all deployment options
- **[docs/LOCAL-SETUP.md](docs/LOCAL-SETUP.md)** - Complete local Kubernetes guide
- **[docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)** - Detailed AWS EKS deployment guide
- **[docs/COST-OPTIMIZATION.md](docs/COST-OPTIMIZATION.md)** - Cost comparison and optimization tips

### Project-Specific

- **[mcp-dynamodb/README.md](mcp-dynamodb/README.md)** - MCP server documentation
- **[mcp-dynamodb/examples.md](mcp-dynamodb/examples.md)** - Usage examples

---

## 🎯 Use Cases

### Learning & Development
→ Use **Local Kubernetes** (Free)
```bash
./deployment-scripts/setup-local-k8s.sh
```

### Testing in Local Machine
→ Use **Minikube** with port forwarding (Free)
```bash
kubectl port-forward service/react-hello-world-service 8080:80
```

### Production Deployment
→ Use **AWS EKS** or **DigitalOcean K8s**
```bash
./deployment-scripts/setup-eks-and-deploy.sh
```

### Working with DynamoDB
→ Use **MCP Server** for Claude integration
```bash
cd mcp-dynamodb && ./setup.sh
```

---

## 💰 Cost Comparison

| Option | Monthly Cost | Best For |
|--------|--------------|----------|
| **Minikube (Local)** | $0 | Learning, Development |
| **AWS Lightsail** | $7 | Simple apps (not K8s) |
| **AWS ECS Fargate** | $15 | Simple containers |
| **DigitalOcean K8s** | $24 | Budget K8s |
| **GKE Autopilot** | $21 | Serverless K8s |
| **AWS EKS** | $90-150 | Production K8s on AWS |

See [docs/COST-OPTIMIZATION.md](docs/COST-OPTIMIZATION.md) for details.

---

## 🛠️ Prerequisites

### For React Development
- Node.js 18+
- npm

### For Local Kubernetes
- Docker Desktop
- Minikube
- kubectl

### For AWS Deployment
- AWS CLI
- eksctl
- kubectl
- helm
- Docker

### For MCP Server
- Node.js 18+
- AWS CLI configured
- Claude Desktop

---

## 🔧 Installation

### Install All Tools (macOS)

```bash
# Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Node.js
brew install node

# Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop

# Kubernetes tools
brew install kubectl minikube helm

# AWS tools
brew install awscli eksctl

# Configure AWS
aws configure
```

---

## 📦 Quick Commands Reference

### React App
```bash
npm install              # Install dependencies
npm run dev              # Development server
npm run build            # Production build
```

### Local Kubernetes
```bash
minikube start           # Start cluster
minikube service <name>  # Access service
minikube dashboard       # Web UI
minikube stop            # Stop cluster
```

### Kubernetes
```bash
kubectl get all          # View all resources
kubectl get pods         # View pods
kubectl logs <pod>       # View logs
kubectl describe <pod>   # Detailed info
kubectl delete -f file   # Delete resources
```

### Docker
```bash
docker build -t name .   # Build image
docker images            # List images
docker ps                # Running containers
docker logs <container>  # View logs
```

---

## 🚦 Getting Started Guide

### New to Everything? Start Here:

1. **Week 1: React Basics**
   ```bash
   npm install
   npm run dev
   # Edit src/App.jsx and see changes
   ```

2. **Week 2: Docker**
   ```bash
   docker build -t react-hello-world .
   docker run -p 8080:80 react-hello-world
   # Visit: http://localhost:8080
   ```

3. **Week 3: Local Kubernetes**
   ```bash
   ./deployment-scripts/setup-local-k8s.sh
   # Learn kubectl commands
   ```

4. **Week 4: MCP Server**
   ```bash
   cd mcp-dynamodb
   ./setup.sh
   # Configure Claude Desktop
   ```

5. **When Ready: Cloud Deployment**
   ```bash
   # Review cost in docs/COST-OPTIMIZATION.md
   ./deployment-scripts/setup-eks-and-deploy.sh
   ```

---

## 🎓 Learning Resources

### Kubernetes
- Official Docs: https://kubernetes.io/docs/tutorials/
- Interactive Tutorial: https://www.katacoda.com/courses/kubernetes
- Practice: Use `minikube dashboard` for visual learning

### React
- Official Tutorial: https://react.dev/learn
- Practice: Modify `src/App.jsx` and rebuild

### Docker
- Official Tutorial: https://docs.docker.com/get-started/
- Practice: Build and run containers locally

### AWS
- Free Tier: https://aws.amazon.com/free/
- EKS Workshop: https://www.eksworkshop.com/

### MCP (Model Context Protocol)
- Documentation: https://modelcontextprotocol.io/
- SDK: https://github.com/modelcontextprotocol/sdk

---

## 🐛 Troubleshooting

### React App Won't Start
```bash
rm -rf node_modules package-lock.json
npm install
npm run dev
```

### Minikube Issues
```bash
minikube delete
minikube start
```

### Docker Build Fails
```bash
# Ensure you're in project root
pwd
# Should show: /Users/bharatkpkbk/icode/claude_projects/first_react_k8

# Clean Docker cache
docker system prune -a
```

### AWS Credentials
```bash
aws configure
aws sts get-caller-identity
```

### MCP Server Not Working
```bash
# Check logs (macOS)
cat ~/Library/Logs/Claude/mcp*.log

# Test server directly
cd mcp-dynamodb
node index.js
```

---

## 🔒 Security Notes

- **.env files**: Never commit to git
- **AWS credentials**: Use IAM roles when possible
- **IP restrictions**: Update regularly in Ingress
- **Secrets**: Use Kubernetes Secrets for sensitive data
- **MCP server**: Limit DynamoDB permissions to specific tables

---

## 🤝 Contributing

This is a learning project. Feel free to:
- Experiment with the code
- Try different configurations
- Add new features
- Create issues for questions

---

## 📝 License

MIT License - Feel free to use for learning and development.

---

## 🎯 Next Steps

Choose your path:

### Path 1: Master Local Development
1. Run `./deployment-scripts/setup-local-k8s.sh`
2. Read [docs/LOCAL-SETUP.md](docs/LOCAL-SETUP.md)
3. Practice kubectl commands
4. Experiment with scaling, updates, rollbacks

### Path 2: Cloud Deployment
1. Review [docs/COST-OPTIMIZATION.md](docs/COST-OPTIMIZATION.md)
2. Choose cloud provider
3. Run appropriate deployment script
4. Monitor costs

### Path 3: MCP Development
1. Set up [mcp-dynamodb/](mcp-dynamodb/)
2. Create test DynamoDB table
3. Practice queries with Claude
4. Build custom MCP servers

---

## 📞 Support

- Check relevant README in each folder
- Review troubleshooting sections in docs
- Test locally first (free!)
- Ask specific questions with error messages

---

## 🎉 Summary

This project contains:
- ✅ Working React app
- ✅ Docker containerization
- ✅ Kubernetes deployment manifests
- ✅ Local (Minikube) setup - FREE
- ✅ AWS EKS deployment scripts
- ✅ Cost optimization guides
- ✅ MCP server for DynamoDB
- ✅ Complete documentation

**Start with local Kubernetes (free) and expand from there!**

```bash
# Get started now:
./deployment-scripts/setup-local-k8s.sh
```

Happy learning! 🚀
