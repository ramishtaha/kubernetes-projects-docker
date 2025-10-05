# 🗄️ Project 2: Stateful Web Application

> **Build a persistent note-taking app with ConfigMaps, Secrets, and PersistentVolumes**

## 📖 Overview

In this project, you'll deploy a stateful web application that persists data across pod restarts. You'll learn how to externalize configuration, securely store credentials, and use persistent storage in Kubernetes.

### What You'll Build
- A Node.js note-taking web application
- Redis for session storage
- Persistent volume for data storage
- Configuration management with ConfigMaps
- Secret management for sensitive data

---

## 🎓 Learning Objectives

- ✅ Use ConfigMaps for application configuration
- ✅ Store sensitive data securely with Secrets
- ✅ Implement persistent storage with PersistentVolumes
- ✅ Deploy StatefulSets for stateful applications
- ✅ Configure multi-container pods
- ✅ Understand volume mounts and storage classes
- ✅ Implement proper data persistence patterns

---

## ⚙️ Prerequisites

- [ ] Completed [Project 1: Hello Kubernetes](../project-01-hello-kubernetes/)
- [ ] Understanding of Pods, Deployments, and Services
- [ ] Kubernetes cluster running on DigitalOcean
- [ ] `kubectl` configured

---

## ⏱️ Estimated Time

- **Implementation**: 3-4 hours
- **Total**: 3-4 hours

---

## 💰 Estimated Cost

- **Cluster (2 nodes)**: ~$0.40 for 4 hours
- **LoadBalancer**: ~$0.06 for 4 hours
- **Block Storage (10GB)**: ~$0.01 for 4 hours
- **Total**: ~$5 (with cleanup)

---

## 📚 Key Concepts

### ConfigMaps
- Store non-sensitive configuration data
- Key-value pairs or configuration files
- Decouple configuration from container images
- Update configuration without rebuilding images

### Secrets
- Store sensitive information (passwords, tokens, keys)
- Base64 encoded (not encrypted by default)
- Can be mounted as files or environment variables
- Best practices for secret management

### PersistentVolumes (PV)
- Storage that exists beyond pod lifecycle
- Provisioned by administrators or dynamically
- Independent of pod lifecycle

### PersistentVolumeClaims (PVC)
- Request for storage by users
- Specify size and access modes
- Bound to PersistentVolumes

### StatefulSets
- For stateful applications needing stable identities
- Ordered deployment and scaling
- Stable network identities
- Persistent storage per pod

---

## 🏗️ Architecture

This project will include:
- **Frontend**: Web interface (Deployment)
- **Backend API**: Node.js application (Deployment)
- **Redis**: Session store (StatefulSet)
- **Persistent Storage**: For application data
- **ConfigMaps**: App configuration
- **Secrets**: Database credentials, API keys

---

## 🚀 Coming Soon

This project is currently being developed. Check back soon for:
- Complete step-by-step instructions
- Full application code
- Kubernetes manifests
- Deployment scripts
- Troubleshooting guide

In the meantime, make sure you've completed **[Project 1](../project-01-hello-kubernetes/)** to build a strong foundation.

---

## 📖 Preparation

While waiting for this project, review these concepts:
- [Kubernetes ConfigMaps](https://kubernetes.io/docs/concepts/configuration/configmap/)
- [Kubernetes Secrets](https://kubernetes.io/docs/concepts/configuration/secret/)
- [Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)

---

**Previous**: [Project 1 - Hello Kubernetes](../project-01-hello-kubernetes/) | **Next**: Project 3 - Multi-Tier Application (Coming Soon)

*This project will be available soon as part of the complete Kubernetes learning path.*
