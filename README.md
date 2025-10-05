# 🚀 Kubernetes Project-Based Learning Path

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-v1.31-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![DigitalOcean](https://img.shields.io/badge/DigitalOcean-0080FF?logo=digitalocean&logoColor=white)](https://www.digitalocean.com/)

> **A complete hands-on guide to mastering Kubernetes through 10 progressive projects - from absolute beginner to production-ready deployments**

## 🎯 About This Learning Path

This repository contains a **complete, self-contained learning path** for Kubernetes beginners. No prior DevOps or container orchestration experience required! Each project is designed to be:

- ✅ **Self-contained**: All code, manifests, and documentation included
- ✅ **Hands-on**: Learn by building real applications
- ✅ **Progressive**: Gradually increase complexity
- ✅ **Cost-effective**: Optimized for DigitalOcean's $200 free trial
- ✅ **Production-focused**: Learn industry best practices

## 💰 Budget Planning

**Total Estimated Cost**: ~$80-120 using DigitalOcean credits (if you complete all projects sequentially and clean up properly)

- **DOKS Cluster**: ~$0.10/hour (smallest node pool)
- **LoadBalancers**: ~$12/month each (~$0.016/hour)
- **Block Storage**: ~$0.15/GB/month
- **Container Registry**: $5/month (if used)

> 💡 **Pro Tip**: Always run cleanup scripts after each project to maximize your $200 credits!

## 📚 Learning Path Overview

### Beginner Track (Projects 1-4)
Learn Kubernetes fundamentals and core concepts

| Project | Focus Areas | Duration | Cost |
|---------|------------|----------|------|
| [**01 - Hello Kubernetes**](./project-01-hello-kubernetes/) | Pods, Services, Deployments, LoadBalancer | 2-3 hours | ~$2 |
| [**02 - Stateful Web App**](./project-02-stateful-web-app/) | ConfigMaps, Secrets, PersistentVolumes, StatefulSets | 3-4 hours | ~$5 |
| [**03 - Multi-Tier Application**](./project-03-multi-tier-app/) | Multi-container pods, Networking, Service discovery | 4-5 hours | ~$8 |
| [**04 - Database-Backed API**](./project-04-database-backed-api/) | StatefulSets, Storage classes, Init containers | 4-5 hours | ~$10 |

### Intermediate Track (Projects 5-7)
Production patterns and package management

| Project | Focus Areas | Duration | Cost |
|---------|------------|----------|------|
| [**05 - Helm Package Manager**](./project-05-helm-package-manager/) | Helm charts, Templating, Chart repositories | 4-5 hours | ~$12 |
| [**06 - Ingress & TLS**](./project-06-ingress-tls/) | Ingress controllers, cert-manager, TLS automation | 5-6 hours | ~$15 |
| [**07 - Monitoring & Observability**](./project-07-monitoring-observability/) | Prometheus, Grafana, Logging, Metrics | 6-8 hours | ~$18 |

### Advanced Track (Projects 8-10)
Production-grade deployments and automation

| Project | Focus Areas | Duration | Cost |
|---------|------------|----------|------|
| [**08 - CI/CD Pipeline**](./project-08-cicd-pipeline/) | GitHub Actions, ArgoCD, GitOps workflows | 6-8 hours | ~$20 |
| [**09 - Service Mesh**](./project-09-service-mesh/) | Istio, Traffic management, mTLS, Observability | 8-10 hours | ~$25 |
| [**10 - Production Deployment**](./project-10-production-deployment/) | Auto-scaling, Health checks, RBAC, Network policies | 8-12 hours | ~$30 |

## 🛠️ Prerequisites

### Required Knowledge
- Basic terminal/command-line skills
- Basic understanding of what containers are (helpful but not required)
- Willingness to learn and experiment!

### Required Accounts
1. **DigitalOcean Account** - [Sign up here](https://www.digitalocean.com/) for $200 free trial
2. **GitHub Account** - For version control and CI/CD (Projects 8+)
3. **Docker Hub Account** (free) - For container images

### Required Tools
You'll install these as part of the learning path:
- `kubectl` - Kubernetes command-line tool
- `doctl` - DigitalOcean command-line tool
- `helm` - Kubernetes package manager (Project 5+)
- `git` - Version control

## 🚀 Getting Started

### Step 1: Initial Setup
Start with our setup guide to configure your environment:

```bash
# Follow the setup guide first
📖 Read: resources/setup-digitalocean.md
```

This will help you:
- Create a DigitalOcean account and get $200 credits
- Install required CLI tools
- Create your first Kubernetes cluster
- Configure kubectl access

### Step 2: Start with Project 1
Once setup is complete, jump into your first project:

```bash
cd project-01-hello-kubernetes
# Open README.md and follow the guide
```

### Step 3: Progress Through Projects
Complete each project in order. Each project builds on concepts from previous ones.

## 📖 Additional Resources

- [**DigitalOcean Setup Guide**](./resources/setup-digitalocean.md) - Account creation, cluster setup, cost management
- [**kubectl Cheatsheet**](./resources/kubectl-cheatsheet.md) - Essential commands for daily use
- [**Troubleshooting Guide**](./resources/troubleshooting.md) - Common issues and solutions

## 🎓 What You'll Learn

By completing all 10 projects, you'll master:

### Core Kubernetes Concepts
- Pods, Deployments, Services, StatefulSets
- ConfigMaps, Secrets, PersistentVolumes
- Namespaces, Labels, Selectors
- Resource management and scaling

### Networking
- Service types (ClusterIP, NodePort, LoadBalancer)
- Ingress controllers and routing
- Network policies and security
- Service mesh architecture

### Storage
- PersistentVolumes and PersistentVolumeClaims
- Storage classes and dynamic provisioning
- StatefulSet storage management

### Package Management
- Helm charts creation and deployment
- Chart repositories and versioning
- Templating and values management

### CI/CD & GitOps
- Automated builds with GitHub Actions
- Container image management
- GitOps with ArgoCD
- Deployment automation

### Observability
- Metrics collection with Prometheus
- Visualization with Grafana
- Logging aggregation
- Distributed tracing

### Production Patterns
- Health checks and probes
- Auto-scaling (HPA, VPA)
- RBAC and security policies
- High availability patterns
- Disaster recovery

## 🏗️ Project Structure

Each project follows a consistent structure:

```
project-XX-name/
├── README.md              # Complete step-by-step guide
└── assets/
    ├── app/               # Application source code
    │   ├── src/
    │   ├── Dockerfile
    │   └── package.json (or equivalent)
    ├── manifests/         # Kubernetes YAML files
    │   ├── deployment.yaml
    │   ├── service.yaml
    │   └── ...
    └── scripts/           # Automation scripts
        ├── deploy.sh
        ├── verify.sh
        └── cleanup.sh
```

## 🤝 Contributing

Found an issue? Have a suggestion? Contributions are welcome!

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Kubernetes community for excellent documentation
- DigitalOcean for providing accessible cloud infrastructure
- All contributors and learners who help improve this guide

## 💬 Support

- **Issues**: Open an issue on GitHub for bugs or questions
- **Discussions**: Use GitHub Discussions for general questions
- **Twitter**: Share your progress with #KubernetesLearning

---

## 🎯 Quick Navigation

### By Difficulty
- **Absolute Beginner**: Start with Projects 1-2
- **Some Container Experience**: Start with Project 3
- **Some Kubernetes Knowledge**: Jump to Project 5
- **Looking for Production Patterns**: Projects 8-10

### By Interest Area
- **Application Development**: Projects 1-4, 8
- **Infrastructure**: Projects 5-7, 10
- **Security**: Projects 6, 9, 10
- **Observability**: Projects 7, 9
- **Automation**: Projects 8, 10

---

**Ready to start?** → Head to [DigitalOcean Setup Guide](./resources/setup-digitalocean.md) or jump straight to [Project 1](./project-01-hello-kubernetes/)

**Happy Learning! 🎉**
