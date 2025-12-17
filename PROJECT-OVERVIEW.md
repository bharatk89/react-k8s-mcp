# Project Overview - Quick Reference

## 📁 Organized Structure

```
first_react_k8/
│
├── 📱 React App (Main Application)
│   ├── src/                  # React source code
│   │   ├── App.jsx          # Main component (Hello World)
│   │   ├── main.jsx         # Entry point
│   │   └── assets/          # Images, styles
│   ├── public/              # Static files
│   ├── package.json         # Dependencies
│   └── Dockerfile          # Container build
│
├── ☸️  Kubernetes (Deployment Manifests)
│   └── k8s-deployment.yaml  # Deployment, Service, Ingress
│
├── 🚀 Deployment Scripts (Automated Setup)
│   ├── setup-local-k8s.sh          # Local Minikube (FREE)
│   ├── setup-eks-and-deploy.sh     # Full AWS EKS ($150/mo)
│   ├── setup-eks-fargate.sh        # EKS Fargate ($90/mo)
│   └── deploy.sh                   # Deploy to existing cluster
│
├── 🔧 MCP Server (DynamoDB Integration)
│   ├── index.js             # MCP server code
│   ├── package.json         # Dependencies
│   ├── setup.sh            # Setup script
│   ├── README.md           # Documentation
│   └── examples.md         # Usage examples
│
└── 📚 Documentation
    ├── QUICKSTART.md           # Quick reference
    ├── LOCAL-SETUP.md          # Local K8s guide
    ├── DEPLOYMENT.md           # AWS deployment guide
    └── COST-OPTIMIZATION.md    # Cost comparisons
```

---

## 🎯 What Each Part Does

### 1. React App (`src/`)
- Simple "Hello World" React application
- Built with Vite for fast development
- Ready to containerize and deploy

**Use when:** Developing the app, making changes

---

### 2. Kubernetes (`kubernetes/`)
- Deployment manifest for 3 replica pods
- ClusterIP service for internal routing
- Ingress with IP whitelisting for security

**Use when:** Deploying to any Kubernetes cluster

---

### 3. Deployment Scripts (`deployment-scripts/`)
Four automated deployment options:

| Script | Use Case | Cost | Time |
|--------|----------|------|------|
| `setup-local-k8s.sh` | Learning & Testing | $0 | 2 min |
| `deploy.sh` | Existing K8s cluster | - | 5 min |
| `setup-eks-fargate.sh` | AWS serverless K8s | $90/mo | 20 min |
| `setup-eks-and-deploy.sh` | Full AWS EKs | $150/mo | 20 min |

**Use when:** Want one-command deployment

---

### 4. MCP Server (`mcp-dynamodb/`)
- Connects Claude to AWS DynamoDB
- Provides tools for scan, query, get, put, delete, update
- Works with Claude Desktop

**Use when:** Need to interact with DynamoDB through Claude

---

### 5. Documentation (`docs/`)
Comprehensive guides for all scenarios:
- Quick start guide
- Local development
- Cloud deployment
- Cost optimization

**Use when:** Learning, troubleshooting, planning deployment

---

## 🚦 Getting Started - Choose Your Path

### Just Learning? (Recommended)
```bash
# Free local Kubernetes
./deployment-scripts/setup-local-k8s.sh
```

### Need AWS Deployment?
```bash
# Review costs first
cat docs/COST-OPTIMIZATION.md

# Then deploy
./deployment-scripts/setup-eks-and-deploy.sh
```

### Want to Use DynamoDB with Claude?
```bash
# Setup MCP server
cd mcp-dynamodb
./setup.sh
```

### Just Want to Run React Locally?
```bash
npm install
npm run dev
```

---

## 📊 File Count Summary

- **React App**: 8 files (src/, public/, config)
- **Kubernetes**: 1 manifest file
- **Deployment Scripts**: 4 shell scripts
- **MCP Server**: 4 files
- **Documentation**: 4 markdown files
- **Config**: 5 files (Docker, package.json, etc.)

**Total: ~26 organized files**

---

## 🔍 Find What You Need

### "How do I run this locally for free?"
→ `./deployment-scripts/setup-local-k8s.sh`
→ Read `docs/LOCAL-SETUP.md`

### "How much does AWS cost?"
→ Read `docs/COST-OPTIMIZATION.md`

### "How do I deploy to AWS?"
→ `./deployment-scripts/setup-eks-and-deploy.sh`
→ Read `docs/DEPLOYMENT.md`

### "How do I use DynamoDB with Claude?"
→ `cd mcp-dynamodb && ./setup.sh`
→ Read `mcp-dynamodb/README.md`

### "What's the React app?"
→ Look in `src/App.jsx`
→ Run `npm run dev`

### "What are the Kubernetes files?"
→ Look in `kubernetes/k8s-deployment.yaml`

---

## 🎓 Learning Path

### Week 1: React Basics
1. Open `src/App.jsx`
2. Run `npm run dev`
3. Make changes and see live updates
4. Read React docs: https://react.dev/learn

### Week 2: Docker
1. Review `Dockerfile`
2. Build: `docker build -t react-hello-world .`
3. Run: `docker run -p 8080:80 react-hello-world`
4. Visit: http://localhost:8080

### Week 3: Kubernetes
1. Run: `./deployment-scripts/setup-local-k8s.sh`
2. Explore: `kubectl get all`
3. Try: `minikube dashboard`
4. Read: `docs/LOCAL-SETUP.md`

### Week 4: MCP Server
1. Setup: `cd mcp-dynamodb && ./setup.sh`
2. Configure Claude Desktop
3. Test: Ask Claude to scan a DynamoDB table
4. Read: `mcp-dynamodb/examples.md`

### When Ready: Cloud
1. Review: `docs/COST-OPTIMIZATION.md`
2. Choose: AWS EKS, DigitalOcean, or GKE
3. Deploy: Run appropriate script
4. Monitor: Check costs regularly

---

## ⚡ Quick Commands

```bash
# React Development
npm run dev                              # Start dev server
npm run build                            # Build for production

# Local Kubernetes
./deployment-scripts/setup-local-k8s.sh  # One-command setup
minikube dashboard                       # Visual interface
kubectl get all                          # See everything

# AWS Deployment
./deployment-scripts/setup-eks-and-deploy.sh  # Full setup

# MCP Server
cd mcp-dynamodb && ./setup.sh            # Setup DynamoDB MCP

# Docker
docker build -t react-hello-world .      # Build image
docker run -p 8080:80 react-hello-world  # Run container
```

---

## 🆘 Quick Troubleshooting

**App won't start?**
```bash
rm -rf node_modules && npm install && npm run dev
```

**Minikube issues?**
```bash
minikube delete && minikube start
```

**AWS credentials?**
```bash
aws configure
```

**MCP server not working?**
```bash
cat ~/Library/Logs/Claude/mcp*.log
```

---

## 📞 Where to Get Help

1. **Main README**: [README.md](README.md)
2. **Documentation**: Check `docs/` folder
3. **MCP Guide**: `mcp-dynamodb/README.md`
4. **Examples**: `mcp-dynamodb/examples.md`

---

## ✅ What's Included

- ✅ Working React "Hello World" app
- ✅ Docker containerization
- ✅ Kubernetes deployment manifests
- ✅ Local Minikube setup (FREE)
- ✅ AWS EKS deployment automation
- ✅ DynamoDB MCP server for Claude
- ✅ Complete documentation
- ✅ Cost optimization guides
- ✅ Troubleshooting tips

---

## 🎯 Next Step

**Start with the free option:**

```bash
./deployment-scripts/setup-local-k8s.sh
```

Then explore the other parts as you learn!

---

See [README.md](README.md) for complete details.
