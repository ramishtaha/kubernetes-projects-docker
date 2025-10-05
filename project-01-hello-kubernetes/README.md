# 🎯 Project 1: Hello Kubernetes - Your First Deployment

> **Deploy your first containerized application to Kubernetes and expose it to the internet**

## 📖 Overview

Welcome to your first Kubernetes project! In this hands-on guide, you'll deploy a simple Node.js web application to your Kubernetes cluster and expose it to the internet using a DigitalOcean LoadBalancer. By the end, you'll understand the core Kubernetes building blocks: **Pods**, **Deployments**, and **Services**.

### What You'll Build
A "Hello World" web application that:
- Runs in multiple containers for high availability
- Automatically restarts if it crashes
- Load balances traffic across multiple instances
- Is accessible from anywhere on the internet

---

## 🎓 Learning Objectives

By completing this project, you will:

- ✅ Understand what Pods, Deployments, and Services are
- ✅ Deploy your first containerized application
- ✅ Expose an application to the internet using a LoadBalancer
- ✅ Scale applications up and down
- ✅ View logs and debug running containers
- ✅ Perform rolling updates without downtime
- ✅ Use kubectl for basic cluster operations

---

## ⚙️ Prerequisites

### Required
- [ ] DigitalOcean account with Kubernetes cluster running
- [ ] `kubectl` installed and configured
- [ ] `doctl` installed (optional but helpful)
- [ ] Completed [DigitalOcean Setup Guide](../resources/setup-digitalocean.md)

### Recommended
- [ ] Basic understanding of what containers are
- [ ] Familiarity with command-line interfaces
- [ ] Text editor (VS Code recommended)

### Verify Setup
```powershell
# Check cluster connection
kubectl get nodes

# Should show 2 nodes in Ready status
```

---

## ⏱️ Estimated Time

- **Setup & Deployment**: 30-45 minutes
- **Exploration & Learning**: 30-45 minutes  
- **Total**: 1-1.5 hours

---

## 💰 Estimated Cost

- **Cluster (2 nodes)**: ~$0.10/hour = ~$0.15 for this project
- **LoadBalancer**: ~$0.016/hour = ~$0.02 for this project
- **Total**: ~$0.17 (assuming 1 hour + proper cleanup)

> 💡 **Remember**: Always run the cleanup script when done!

---

## 🏗️ Architecture Diagram

```mermaid
graph TB
    subgraph "Internet"
        User[👤 User Browser]
    end
    
    subgraph "DigitalOcean Cloud"
        LB[⚖️ LoadBalancer<br/>External IP: x.x.x.x<br/>Port 80]
        
        subgraph "Kubernetes Cluster"
            Service[📡 Service<br/>hello-kubernetes<br/>Type: LoadBalancer]
            
            subgraph "Deployment: hello-kubernetes"
                Pod1[📦 Pod 1<br/>hello-app:1.0<br/>Port 3000]
                Pod2[📦 Pod 2<br/>hello-app:1.0<br/>Port 3000]
                Pod3[📦 Pod 3<br/>hello-app:1.0<br/>Port 3000]
            end
        end
    end
    
    User -->|HTTP Request| LB
    LB -->|Routes to| Service
    Service -->|Load Balances| Pod1
    Service -->|Load Balances| Pod2
    Service -->|Load Balances| Pod3
    
    style LB fill:#0080FF
    style Service fill:#326CE5
    style Pod1 fill:#4CAF50
    style Pod2 fill:#4CAF50
    style Pod3 fill:#4CAF50
```

### Architecture Explained

1. **User**: Makes HTTP requests from their browser
2. **LoadBalancer**: DigitalOcean's external load balancer (public IP address)
3. **Service**: Kubernetes Service that routes traffic to healthy Pods
4. **Deployment**: Manages 3 replicas of the application
5. **Pods**: Individual instances of the containerized application

**Traffic Flow**:
1. User → LoadBalancer (External IP)
2. LoadBalancer → Service (Port 80)
3. Service → Pod (Port 3000)
4. Pod → Responds with "Hello Kubernetes!"

---

## 📁 Project Structure

```
project-01-hello-kubernetes/
├── README.md (this file)
└── assets/
    ├── app/
    │   ├── package.json          # Node.js dependencies
    │   ├── server.js             # Application code
    │   └── Dockerfile            # Container image definition
    ├── manifests/
    │   ├── deployment.yaml       # Deployment configuration
    │   └── service.yaml          # Service configuration
    └── scripts/
        ├── deploy.ps1            # Automated deployment
        ├── verify.ps1            # Verification script
        └── cleanup.ps1           # Resource cleanup
```

---

## 🚀 Step-by-Step Instructions

### Step 1: Understand the Application

Let's look at what we're deploying first.

**Navigate to the project:**
```powershell
cd "c:\Users\ramishtaha\Desktop\kubernetes project\project-01-hello-kubernetes"
```

**View the application code:**
```powershell
# Open in VS Code
code assets/app/server.js

# Or view in terminal
Get-Content assets/app/server.js
```

The application is a simple Node.js Express server that:
- Listens on port 3000
- Returns "Hello Kubernetes!" with hostname and timestamp
- Includes health check endpoints

---

### Step 2: Build and Push Container Image

We'll use DigitalOcean's Container Registry to store our image.

#### Option A: Use Pre-Built Image (Easiest)

We've already built the image for you! Skip to Step 3.

#### Option B: Build Your Own Image (Optional Learning)

<details>
<summary>Click to expand build instructions</summary>

**Install Docker Desktop** (if not already):
- Download from: https://www.docker.com/products/docker-desktop/

**Create DigitalOcean Container Registry:**
```powershell
# Create registry (one-time setup)
doctl registry create hello-k8s-registry

# Login to registry
doctl registry login
```

**Build and push image:**
```powershell
# Navigate to app directory
cd assets/app

# Build image
docker build -t registry.digitalocean.com/hello-k8s-registry/hello-app:1.0 .

# Push to registry
docker push registry.digitalocean.com/hello-k8s-registry/hello-app:1.0

# Return to project root
cd ../..
```

**Update manifests:**
```powershell
# Edit deployment.yaml to use your image
# Change: image: digitalocean/hello-kubernetes:1.0
# To: image: registry.digitalocean.com/hello-k8s-registry/hello-app:1.0
```

</details>

---

### Step 3: Review Kubernetes Manifests

Before deploying, understand what each YAML file does.

#### Deployment Manifest

```powershell
# View deployment configuration
Get-Content assets/manifests/deployment.yaml
```

**Key sections explained:**

```yaml
apiVersion: apps/v1          # API version for Deployments
kind: Deployment             # Resource type
metadata:
  name: hello-kubernetes     # Deployment name
spec:
  replicas: 3               # Number of Pod copies
  selector:
    matchLabels:
      app: hello-kubernetes  # Which Pods this manages
  template:                  # Pod template
    metadata:
      labels:
        app: hello-kubernetes
    spec:
      containers:
      - name: hello-app
        image: digitalocean/hello-kubernetes:1.0  # Container image
        ports:
        - containerPort: 3000                     # App listens here
```

**What this does:**
- Creates 3 identical Pods running our application
- If a Pod crashes, automatically creates a new one
- Labels Pods with `app: hello-kubernetes` for Service to find

#### Service Manifest

```powershell
# View service configuration
Get-Content assets/manifests/service.yaml
```

**Key sections explained:**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: hello-kubernetes
spec:
  type: LoadBalancer        # Creates external load balancer
  selector:
    app: hello-kubernetes   # Routes to Pods with this label
  ports:
  - protocol: TCP
    port: 80               # LoadBalancer listens on port 80
    targetPort: 3000       # Forwards to Pod port 3000
```

**What this does:**
- Creates a DigitalOcean LoadBalancer
- Routes external traffic (port 80) to Pods (port 3000)
- Distributes load across all healthy Pods

---

### Step 4: Deploy the Application

Time to deploy! We'll do this step-by-step.

#### 4.1 Create the Deployment

```powershell
# Apply the Deployment manifest
kubectl apply -f assets/manifests/deployment.yaml
```

**Expected output:**
```
deployment.apps/hello-kubernetes created
```

#### 4.2 Verify Pods are Creating

```powershell
# Watch Pods being created
kubectl get pods --watch
```

You'll see something like:
```
NAME                               READY   STATUS              RESTARTS   AGE
hello-kubernetes-xxxxxxxxx-xxxxx   0/1     ContainerCreating   0          5s
hello-kubernetes-xxxxxxxxx-yyyyy   0/1     ContainerCreating   0          5s
hello-kubernetes-xxxxxxxxx-zzzzz   0/1     ContainerCreating   0          5s
```

Wait until all show `Running` and `1/1` READY:
```
NAME                               READY   STATUS    RESTARTS   AGE
hello-kubernetes-xxxxxxxxx-xxxxx   1/1     Running   0          45s
hello-kubernetes-xxxxxxxxx-yyyyy   1/1     Running   0          45s
hello-kubernetes-xxxxxxxxx-zzzzz   1/1     Running   0          45s
```

Press `Ctrl+C` to stop watching.

> ⏳ **This takes 30-60 seconds** - Kubernetes is pulling the image and starting containers.

#### 4.3 Check Deployment Status

```powershell
# View Deployment
kubectl get deployment hello-kubernetes
```

**Expected output:**
```
NAME               READY   UP-TO-DATE   AVAILABLE   AGE
hello-kubernetes   3/3     3            3           1m
```

All columns should show `3`:
- **READY**: 3/3 Pods are running
- **UP-TO-DATE**: 3 Pods have latest configuration
- **AVAILABLE**: 3 Pods are ready to serve traffic

---

### Step 5: Expose with Service

Now let's create the LoadBalancer to expose our app to the internet.

#### 5.1 Create the Service

```powershell
# Apply the Service manifest
kubectl apply -f assets/manifests/service.yaml
```

**Expected output:**
```
service/hello-kubernetes created
```

#### 5.2 Wait for External IP

DigitalOcean needs to provision a LoadBalancer - this takes 2-3 minutes.

```powershell
# Watch for external IP assignment
kubectl get service hello-kubernetes --watch
```

You'll see:
```
NAME               TYPE           CLUSTER-IP      EXTERNAL-IP   PORT(S)        AGE
hello-kubernetes   LoadBalancer   10.245.x.x      <pending>     80:xxxxx/TCP   10s
```

Wait for `EXTERNAL-IP` to change from `<pending>` to an actual IP:
```
NAME               TYPE           CLUSTER-IP      EXTERNAL-IP      PORT(S)        AGE
hello-kubernetes   LoadBalancer   10.245.x.x      134.209.x.x      80:xxxxx/TCP   2m
```

Press `Ctrl+C` once you see the IP.

> ⏳ **This takes 2-3 minutes** - DigitalOcean is creating the load balancer.

#### 5.3 Save the External IP

```powershell
# Get the external IP
$EXTERNAL_IP = kubectl get service hello-kubernetes -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
Write-Host "Your application is available at: http://$EXTERNAL_IP"
```

---

### Step 6: Test the Application

#### 6.1 Access in Browser

Open your browser and navigate to:
```
http://<EXTERNAL-IP>
```

Replace `<EXTERNAL-IP>` with the IP from Step 5.

**Expected response:**
```json
{
  "message": "Hello from Kubernetes!",
  "hostname": "hello-kubernetes-xxxxxxxxx-xxxxx",
  "timestamp": "2025-10-05T12:34:56.789Z",
  "version": "1.0"
}
```

#### 6.2 Test with curl

```powershell
# Make HTTP request
Invoke-WebRequest -Uri "http://$EXTERNAL_IP" -UseBasicParsing | Select-Object -ExpandProperty Content
```

#### 6.3 Test Load Balancing

Refresh multiple times or run:

```powershell
# Make 10 requests
1..10 | ForEach-Object {
    $response = Invoke-WebRequest -Uri "http://$EXTERNAL_IP" -UseBasicParsing | ConvertFrom-Json
    Write-Host "Request $_ - Hostname: $($response.hostname)"
    Start-Sleep -Milliseconds 500
}
```

**Expected output:**
```
Request 1 - Hostname: hello-kubernetes-abc123-xxxxx
Request 2 - Hostname: hello-kubernetes-abc123-yyyyy
Request 3 - Hostname: hello-kubernetes-abc123-zzzzz
Request 4 - Hostname: hello-kubernetes-abc123-xxxxx
...
```

Notice the hostname changes - traffic is being load balanced across Pods! 🎉

---

### Step 7: Explore and Experiment

Now that your app is running, let's explore Kubernetes features.

#### 7.1 View Pod Details

```powershell
# List all Pods
kubectl get pods

# Describe a specific Pod (replace with actual Pod name)
kubectl describe pod <pod-name>
```

Look for:
- **Events**: Shows creation, image pull, startup
- **Conditions**: Ready, Initialized, etc.
- **IP Address**: Internal cluster IP

#### 7.2 View Application Logs

```powershell
# Get Pod name
$POD_NAME = kubectl get pods -l app=hello-kubernetes -o jsonpath='{.items[0].metadata.name}'

# View logs
kubectl logs $POD_NAME

# Follow logs in real-time
kubectl logs $POD_NAME -f
```

Make some requests to your app and watch logs update!

#### 7.3 Execute Commands in Pod

```powershell
# Get interactive shell in Pod
kubectl exec -it $POD_NAME -- /bin/sh

# Inside the Pod, run:
# hostname
# whoami
# env | grep KUBERNETES
# exit
```

#### 7.4 Scale the Application

Let's scale from 3 to 5 replicas:

```powershell
# Scale up
kubectl scale deployment hello-kubernetes --replicas=5

# Watch Pods
kubectl get pods --watch
```

You'll see 2 new Pods being created!

```powershell
# Scale back down
kubectl scale deployment hello-kubernetes --replicas=3

# Watch Pods terminate
kubectl get pods --watch
```

#### 7.5 Perform Rolling Update

Let's simulate updating the application:

```powershell
# Update the image (simulated new version)
kubectl set image deployment/hello-kubernetes hello-app=digitalocean/hello-kubernetes:1.1

# Watch rollout
kubectl rollout status deployment/hello-kubernetes

# View rollout history
kubectl rollout history deployment/hello-kubernetes
```

**Rollback if needed:**
```powershell
kubectl rollout undo deployment/hello-kubernetes
```

#### 7.6 Test Self-Healing

Let's delete a Pod and watch Kubernetes recreate it:

```powershell
# Delete one Pod
$POD_TO_DELETE = kubectl get pods -l app=hello-kubernetes -o jsonpath='{.items[0].metadata.name}'
kubectl delete pod $POD_TO_DELETE

# Immediately watch
kubectl get pods --watch
```

You'll see:
1. The deleted Pod enters `Terminating` state
2. A new Pod is immediately created (`ContainerCreating`)
3. New Pod becomes `Running`
4. Deployment maintains 3 replicas at all times!

This is **self-healing** - Kubernetes ensures desired state matches actual state.

---

## ✅ Success Criteria

Mark each item when successfully completed:

### Deployment Success
- [ ] 3 Pods running (`kubectl get pods` shows all Running)
- [ ] Deployment shows 3/3 READY (`kubectl get deployment`)
- [ ] Service has External IP assigned
- [ ] Application accessible in browser
- [ ] Load balancing works (different hostnames on refresh)

### Learning Verification
- [ ] I can explain what a Pod is
- [ ] I can explain what a Deployment is  
- [ ] I can explain what a Service does
- [ ] I can view logs from a Pod
- [ ] I can scale a Deployment
- [ ] I understand how self-healing works

### Cleanup
- [ ] Ran cleanup script (see below)
- [ ] Verified resources deleted
- [ ] LoadBalancer removed from DigitalOcean dashboard

---

## 🔧 Troubleshooting

### Issue: Pods Stuck in `ContainerCreating`

**Symptoms:**
```
NAME                               READY   STATUS              RESTARTS   AGE
hello-kubernetes-xxxxxxxxx-xxxxx   0/1     ContainerCreating   0          5m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
```

Look at Events section at bottom.

**Common Causes:**

1. **Image Pull Error**
   ```
   Failed to pull image: unauthorized or not found
   ```
   **Solution**: Verify image exists. For this project, use:
   ```yaml
   image: digitalocean/hello-kubernetes:1.0
   ```

2. **Insufficient Resources**
   ```
   FailedScheduling: Insufficient cpu/memory
   ```
   **Solution**: Scale down other deployments or use smaller resource requests

3. **Network Issues**
   **Solution**: Wait 2-3 minutes. If persists, check cluster health:
   ```powershell
   kubectl get nodes
   ```

---

### Issue: Service External IP Stuck on `<pending>`

**Symptoms:**
```
NAME               TYPE           EXTERNAL-IP   PORT(S)        AGE
hello-kubernetes   LoadBalancer   <pending>     80:xxxxx/TCP   10m
```

**Diagnosis:**
```powershell
kubectl describe service hello-kubernetes
```

**Solutions:**

1. **Wait Longer**: LoadBalancer provisioning takes 2-5 minutes
2. **Check DigitalOcean Dashboard**:
   - Go to Networking → Load Balancers
   - Should see new LoadBalancer being created
3. **Check Cluster Region**: Ensure cluster region supports LoadBalancers
4. **Recreate Service**:
   ```powershell
   kubectl delete service hello-kubernetes
   kubectl apply -f assets/manifests/service.yaml
   ```

---

### Issue: Cannot Access Application in Browser

**Symptoms:**
- Browser shows "Can't reach this site" or timeout

**Diagnosis Steps:**

1. **Verify External IP**:
   ```powershell
   kubectl get service hello-kubernetes
   ```
   Make sure EXTERNAL-IP is not `<pending>`

2. **Check Pods are Running**:
   ```powershell
   kubectl get pods
   ```
   All should show `Running` and `1/1` READY

3. **Check Service Endpoints**:
   ```powershell
   kubectl get endpoints hello-kubernetes
   ```
   Should show multiple IP:port combinations (one per Pod)

4. **Test from Cluster**:
   ```powershell
   # Port-forward to bypass LoadBalancer
   kubectl port-forward service/hello-kubernetes 8080:80
   ```
   Then access http://localhost:8080 in browser

**Solutions:**

- **Firewall/Network Issue**: Try from different network
- **Wrong Port**: Ensure using port 80 (not 3000)
- **Service Misconfiguration**: Check service.yaml selector matches deployment labels

---

### Issue: Different Pod Every Request (Even Rapidly)

**This is expected behavior!** The LoadBalancer distributes traffic across all Pods.

If you want to test a specific Pod:
```powershell
# Port forward to specific Pod
$POD_NAME = kubectl get pods -l app=hello-kubernetes -o jsonpath='{.items[0].metadata.name}'
kubectl port-forward pod/$POD_NAME 8080:3000
```

Access http://localhost:8080 - now you're hitting one specific Pod.

---

### Issue: Pods Restarting Frequently

**Symptoms:**
```
NAME                               READY   STATUS    RESTARTS   AGE
hello-kubernetes-xxxxxxxxx-xxxxx   1/1     Running   5          2m
```

**Diagnosis:**
```powershell
# Check logs for errors
kubectl logs <pod-name> --previous

# Check Pod events
kubectl describe pod <pod-name>
```

**Common Causes:**
- Application crash (check logs)
- Failed health checks (liveness/readiness probes)
- Out of memory

---

## 🧹 Cleanup Instructions

**IMPORTANT**: Always clean up to save your DigitalOcean credits!

### Automated Cleanup (Recommended)

```powershell
# Run cleanup script
.\assets\scripts\cleanup.ps1
```

### Manual Cleanup

If you prefer to do it manually:

```powershell
# Delete Service (removes LoadBalancer)
kubectl delete service hello-kubernetes

# Wait for LoadBalancer deletion (saves $12/month!)
# Check DigitalOcean dashboard: Networking → Load Balancers

# Delete Deployment (removes Pods)
kubectl delete deployment hello-kubernetes

# Verify everything is gone
kubectl get all
```

### Verify Cleanup

```powershell
# Should show no resources
kubectl get pods
kubectl get deployments
kubectl get services

# Check DigitalOcean dashboard
# Networking → Load Balancers should be empty
```

---

## 📚 Key Concepts Learned

### 🔷 Pods
- Smallest deployable unit in Kubernetes
- Contains one or more containers
- Shares network and storage
- Ephemeral (can be replaced anytime)

### 🔷 Deployments
- Manages ReplicaSets
- Ensures desired number of Pods running
- Provides declarative updates
- Enables rolling updates and rollbacks
- Self-healing (recreates failed Pods)

### 🔷 Services
- Stable network endpoint for Pods
- Load balances traffic across Pods
- Types: ClusterIP (internal), NodePort, LoadBalancer (external)
- Uses label selectors to find Pods

### 🔷 Labels & Selectors
- Key-value pairs attached to resources
- Used to organize and select resources
- Services use selectors to find Pods
- Example: `app: hello-kubernetes`

### 🔷 Self-Healing
- Kubernetes monitors desired state
- Automatically recreates failed Pods
- Maintains specified replica count
- No manual intervention needed

### 🔷 Load Balancing
- Distributes traffic across healthy Pods
- DigitalOcean LoadBalancer handles external traffic
- Service handles internal routing
- Automatic health checking

---

## 🎯 What's Next?

Congratulations! 🎉 You've successfully:
- Deployed your first application to Kubernetes
- Exposed it to the internet with a LoadBalancer
- Scaled it up and down
- Tested self-healing capabilities
- Learned core Kubernetes concepts

### Next Project
Ready for more? Head to **[Project 2: Stateful Web Application](../project-02-stateful-web-app/README.md)**

In Project 2, you'll learn:
- **ConfigMaps**: External configuration
- **Secrets**: Secure credential storage
- **PersistentVolumes**: Data persistence
- **StatefulSets**: Ordered, stable deployments

---

## 📖 Additional Learning Resources

### Official Documentation
- [Kubernetes Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)

### Tutorials
- [Kubernetes Basics Interactive Tutorial](https://kubernetes.io/docs/tutorials/kubernetes-basics/)
- [kubectl Cheatsheet](../resources/kubectl-cheatsheet.md)

### Community
- [Kubernetes Slack](https://slack.k8s.io/)
- [DigitalOcean Community](https://www.digitalocean.com/community/tags/kubernetes)

---

## 🤔 Practice Challenges

Want to solidify your knowledge? Try these challenges:

### Challenge 1: Change the Response Message
Modify the application to return your name instead of "Hello from Kubernetes!"

**Hint**: Edit `assets/app/server.js`, rebuild image, update deployment

### Challenge 2: Add Health Checks
Add liveness and readiness probes to the deployment

**Hint**: Look up `livenessProbe` and `readinessProbe` in kubectl explain:
```powershell
kubectl explain deployment.spec.template.spec.containers.livenessProbe
```

### Challenge 3: Use Environment Variables
Pass environment variables to customize the app behavior

**Hint**: Use `env` in container spec

### Challenge 4: Deploy to Different Namespace
Create a namespace called `dev` and deploy the app there

**Hint**:
```powershell
kubectl create namespace dev
kubectl apply -f assets/manifests/ -n dev
```

---

## 📝 Notes Section

Use this space to write down your own observations and learnings:

```
Your notes here...




```

---

**Questions or Issues?** Open an issue on the GitHub repository or check the [Troubleshooting Guide](../resources/troubleshooting.md)

**Ready for the next challenge?** → [Project 2: Stateful Web Application](../project-02-stateful-web-app/README.md)

---

*Last updated: October 2025 | Kubernetes v1.31*
