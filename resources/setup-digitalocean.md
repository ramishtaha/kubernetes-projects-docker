# 🌊 DigitalOcean Setup Guide for Kubernetes Learning

This guide will walk you through setting up your DigitalOcean account, creating a Kubernetes cluster, and installing all necessary tools. Follow each step carefully - this is your foundation for all 10 projects!

## ⏱️ Estimated Time: 45-60 minutes

## 💰 What You'll Spend
- **DigitalOcean Credits**: Get $200 free trial (no charges during setup)
- **Initial Cluster Cost**: ~$0.10/hour (we'll create the smallest possible cluster)

---

## 📋 Table of Contents
1. [Create DigitalOcean Account](#step-1-create-digitalocean-account)
2. [Install Required Tools](#step-2-install-required-tools)
3. [Configure DigitalOcean CLI](#step-3-configure-digitalocean-cli)
4. [Create Your First Kubernetes Cluster](#step-4-create-your-first-kubernetes-cluster)
5. [Verify Installation](#step-5-verify-installation)
6. [Cost Management Setup](#step-6-cost-management-setup)

---

## Step 1: Create DigitalOcean Account

### 1.1 Sign Up for DigitalOcean

1. **Visit**: https://www.digitalocean.com/
2. **Click**: "Sign Up" or "Get Started"
3. **Enter**: Your email and create a password
4. **Verify**: Your email address

### 1.2 Get $200 Free Credits

1. **Navigate to**: https://try.digitalocean.com/freetrialoffer/
   - OR search for "DigitalOcean $200 credit" to find current promotions
2. **Add payment method**: Credit card required (won't be charged during trial)
3. **Verify**: You should see $200 in credits in your account

> ⚠️ **Important**: Even with free credits, add a payment method to activate your account. You won't be charged unless you exceed $200 or after 60 days.

### 1.3 Create a Personal Access Token

You'll need this to use the DigitalOcean CLI:

1. **Login** to DigitalOcean
2. **Click** on your avatar (top right) → **API**
3. **Click** "Generate New Token"
4. **Token Name**: `kubernetes-learning` (or any name you prefer)
5. **Scopes**: Check **both** "Read" and "Write"
6. **Click**: "Generate Token"
7. **COPY THE TOKEN IMMEDIATELY** - You won't see it again!

```bash
# Save your token somewhere safe (NOT in a git repository)
# Example: Create a secure file
# Windows PowerShell:
New-Item -Path "$env:USERPROFILE\.digitalocean" -ItemType Directory -Force
Set-Content -Path "$env:USERPROFILE\.digitalocean\token.txt" -Value "dop_v1_your_token_here"
```

> 🔒 **Security Note**: Treat this token like a password. Never commit it to version control!

---

## Step 2: Install Required Tools

### 2.1 Install kubectl (Kubernetes CLI)

**kubectl** is the command-line tool for interacting with Kubernetes clusters.

#### Windows (PowerShell - Run as Administrator):

```powershell
# Download the latest kubectl
curl.exe -LO "https://dl.k8s.io/release/v1.31.0/bin/windows/amd64/kubectl.exe"

# Create a directory for kubectl
New-Item -Path "$env:USERPROFILE\bin" -ItemType Directory -Force

# Move kubectl to the bin directory
Move-Item -Path ".\kubectl.exe" -Destination "$env:USERPROFILE\bin\kubectl.exe" -Force

# Add to PATH (permanent)
$oldPath = [Environment]::GetEnvironmentVariable("Path", "User")
$newPath = "$oldPath;$env:USERPROFILE\bin"
[Environment]::SetEnvironmentVariable("Path", $newPath, "User")

# Refresh current session PATH
$env:Path = [Environment]::GetEnvironmentVariable("Path", "User")
```

**Verify Installation:**
```powershell
kubectl version --client
```

Expected output:
```
Client Version: v1.31.0
Kustomize Version: v5.4.2
```

#### Alternative: Using Chocolatey (if you have it)
```powershell
choco install kubernetes-cli
```

### 2.2 Install doctl (DigitalOcean CLI)

**doctl** is DigitalOcean's command-line interface.

#### Windows (PowerShell):

```powershell
# Download the latest doctl
$doctlVersion = "1.104.0"
$downloadUrl = "https://github.com/digitalocean/doctl/releases/download/v$doctlVersion/doctl-$doctlVersion-windows-amd64.zip"

# Download
Invoke-WebRequest -Uri $downloadUrl -OutFile "doctl.zip"

# Extract
Expand-Archive -Path "doctl.zip" -DestinationPath "$env:USERPROFILE\bin" -Force

# Clean up
Remove-Item "doctl.zip"
```

**Verify Installation:**
```powershell
doctl version
```

Expected output:
```
doctl version 1.104.0-release
```

#### Alternative: Using Chocolatey
```powershell
choco install doctl
```

### 2.3 Install Docker Desktop (Optional but Recommended)

While not strictly required for Kubernetes, Docker Desktop helps you understand containers.

1. **Download**: https://www.docker.com/products/docker-desktop/
2. **Install**: Run the installer
3. **Restart**: Your computer if prompted
4. **Verify**:
   ```powershell
   docker --version
   ```

### 2.4 Install Git (if not already installed)

```powershell
# Check if git is installed
git --version

# If not installed, download from:
# https://git-scm.com/download/win
# Or use Chocolatey:
choco install git
```

### 2.5 Install a Good Text Editor

We recommend **Visual Studio Code**:
- **Download**: https://code.visualstudio.com/
- **Extensions to install**:
  - Kubernetes (by Microsoft)
  - YAML (by Red Hat)
  - Docker (by Microsoft)

---

## Step 3: Configure DigitalOcean CLI

### 3.1 Authenticate doctl

```powershell
# Use the token you saved earlier
doctl auth init
```

When prompted, paste your Personal Access Token.

**Verify:**
```powershell
doctl account get
```

Expected output (with your account details):
```
Email                    Droplet Limit    Email Verified    Status
your-email@example.com   10               true              active
```

### 3.2 Set Default Region

Choose a region close to you for better performance:

```powershell
# List available regions
doctl compute region list

# Common regions:
# nyc1, nyc3 - New York
# sfo3 - San Francisco
# ams3 - Amsterdam
# sgp1 - Singapore
# lon1 - London
# fra1 - Frankfurt
```

We'll use `nyc3` for examples, but choose the closest to you.

---

## Step 4: Create Your First Kubernetes Cluster

### 4.1 Check Available Kubernetes Versions

```powershell
doctl kubernetes options versions
```

You'll see output like:
```
Slug           Kubernetes Version
1.31.1-do.0    1.31.1
1.30.5-do.0    1.30.5
1.29.9-do.0    1.29.9
```

### 4.2 Check Available Node Sizes

```powershell
doctl kubernetes options sizes
```

For learning, we'll use the smallest size: `s-2vcpu-2gb` or `s-2vcpu-4gb`

### 4.3 Create the Cluster

**Important**: This will start consuming your credits (~$0.10/hour)

```powershell
# Create a small cluster for learning
doctl kubernetes cluster create k8s-learning `
  --region nyc3 `
  --version 1.31.1-do.0 `
  --node-pool "name=worker-pool;size=s-2vcpu-4gb;count=2;auto-scale=false" `
  --wait
```

**Parameters Explained:**
- `k8s-learning`: Cluster name
- `--region nyc3`: Location (change to your preferred region)
- `--version 1.31.1-do.0`: Latest Kubernetes version
- `--node-pool`: Defines worker nodes
  - `name=worker-pool`: Name of the node pool
  - `size=s-2vcpu-4gb`: 2 vCPUs, 4GB RAM per node
  - `count=2`: Number of nodes
  - `auto-scale=false`: No auto-scaling (saves money)
- `--wait`: Wait for cluster creation to complete

**This will take 4-6 minutes**. You'll see:
```
Notice: Cluster is provisioning, waiting for cluster to be running
.........
Notice: Cluster created, fetching credentials
Notice: Adding cluster credentials to kubeconfig file found in "C:\Users\YourName\.kube\config"
Notice: Setting current-context to do-nyc3-k8s-learning
ID                                      Name            Region    Version        Auto Upgrade    Status     Node Pools
abc123-xyz-456                          k8s-learning    nyc3      1.31.1-do.0    false           running    worker-pool
```

### 4.4 Verify kubectl Configuration

```powershell
# Check current context
kubectl config current-context

# Should show: do-nyc3-k8s-learning
```

```powershell
# List all contexts
kubectl config get-contexts
```

Expected output:
```
CURRENT   NAME                   CLUSTER              AUTHINFO                     NAMESPACE
*         do-nyc3-k8s-learning   do-nyc3-k8s-learning do-nyc3-k8s-learning-admin
```

---

## Step 5: Verify Installation

### 5.1 Check Cluster Nodes

```powershell
kubectl get nodes
```

Expected output:
```
NAME                   STATUS   ROLES    AGE     VERSION
worker-pool-xxxxx      Ready    <none>   2m30s   v1.31.1
worker-pool-yyyyy      Ready    <none>   2m25s   v1.31.1
```

> ✅ Both nodes should show "Ready" status

### 5.2 Check Cluster Info

```powershell
kubectl cluster-info
```

Expected output:
```
Kubernetes control plane is running at https://abc123.k8s.ondigitalocean.com
CoreDNS is running at https://abc123.k8s.ondigitalocean.com/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy
```

### 5.3 Check System Pods

```powershell
kubectl get pods --all-namespaces
```

Expected output (should see multiple pods in "Running" state):
```
NAMESPACE     NAME                                    READY   STATUS    RESTARTS   AGE
kube-system   cilium-xxxxx                           1/1     Running   0          5m
kube-system   cilium-operator-yyyyy                  1/1     Running   0          5m
kube-system   coredns-zzzzz                          1/1     Running   0          5m
kube-system   csi-do-node-xxxxx                      2/2     Running   0          5m
kube-system   do-node-agent-xxxxx                    1/1     Running   0          5m
```

### 5.4 Run a Test Deployment

```powershell
# Create a simple nginx deployment
kubectl create deployment nginx-test --image=nginx:latest

# Wait for it to be ready
kubectl wait --for=condition=available --timeout=60s deployment/nginx-test

# Check status
kubectl get deployments
kubectl get pods
```

Expected output:
```
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
nginx-test   1/1     1            1           30s

NAME                          READY   STATUS    RESTARTS   AGE
nginx-test-xxxxx-yyyyy        1/1     Running   0          30s
```

```powershell
# Clean up test
kubectl delete deployment nginx-test
```

---

## Step 6: Cost Management Setup

### 6.1 Set Up Billing Alerts

1. **Login** to DigitalOcean Dashboard
2. **Navigate**: Billing → Alerts
3. **Create Alert**: Set threshold (e.g., $50, $100, $150)
4. **Email**: Ensure you'll receive notifications

### 6.2 Monitor Your Usage

```powershell
# Check cluster cost in DigitalOcean dashboard
# Or use doctl
doctl kubernetes cluster list
```

### 6.3 Important Cost-Saving Tips

1. **Always Clean Up After Projects**
   - Each project includes cleanup scripts
   - Delete LoadBalancers when not in use ($12/month each)
   - Delete unused volumes
   
2. **Don't Run Clusters 24/7**
   - When taking breaks, delete the cluster:
     ```powershell
     doctl kubernetes cluster delete k8s-learning
     ```
   - Recreate when ready to continue (takes ~5 minutes)

3. **Monitor Your Credit Balance**
   ```powershell
   doctl balance get
   ```

4. **Delete the Cluster When Done with All Projects**
   - Cluster: ~$72/month (2 nodes × $36/month)
   - Only pay for actual hours used during learning

---

## 🎯 Setup Complete Checklist

Before moving to Project 1, verify:

- [ ] DigitalOcean account created with $200 credits
- [ ] Personal Access Token generated and saved securely
- [ ] `kubectl` installed and working
- [ ] `doctl` installed and authenticated
- [ ] Kubernetes cluster created and running
- [ ] `kubectl get nodes` shows 2 Ready nodes
- [ ] Test deployment worked successfully
- [ ] Billing alerts configured
- [ ] Git installed (for cloning this repository)
- [ ] Text editor installed (VS Code recommended)

---

## 🔧 Troubleshooting

### Issue: "kubectl: command not found"

**Solution:**
```powershell
# Verify PATH includes the bin directory
$env:Path

# If not, add it again
$env:Path += ";$env:USERPROFILE\bin"

# Make it permanent
[Environment]::SetEnvironmentVariable("Path", $env:Path, "User")
```

### Issue: "doctl auth init" fails

**Solution:**
- Verify token is correct (no extra spaces)
- Generate a new token if needed
- Ensure token has both Read and Write scopes

### Issue: Cluster creation fails

**Possible causes:**
1. **Account not verified**: Check email for verification link
2. **Payment method issue**: Ensure credit card is added
3. **Region unavailable**: Try different region
4. **Resource limits**: Contact DigitalOcean support

**Debug:**
```powershell
# Check account status
doctl account get

# Try different region
doctl compute region list
```

### Issue: Nodes not becoming "Ready"

**Solution:**
```powershell
# Check node details
kubectl describe nodes

# Check system pods
kubectl get pods -n kube-system

# Wait up to 10 minutes for nodes to initialize
# If still not ready after 10 minutes, delete and recreate cluster
```

### Issue: Running out of credits too fast

**Cost-saving measures:**
```powershell
# Delete cluster when not actively using
doctl kubernetes cluster delete k8s-learning

# List all LoadBalancers and delete unused ones
kubectl get services --all-namespaces -o wide
kubectl delete service <service-name> -n <namespace>

# Check DigitalOcean dashboard for orphaned resources
# (Volumes, LoadBalancers, etc.)
```

---

## 📚 Useful Commands Reference

### Cluster Management
```powershell
# List clusters
doctl kubernetes cluster list

# Get cluster details
doctl kubernetes cluster get k8s-learning

# Download kubeconfig
doctl kubernetes cluster kubeconfig save k8s-learning

# Delete cluster (when done)
doctl kubernetes cluster delete k8s-learning
```

### kubectl Context
```powershell
# Show current context
kubectl config current-context

# List all contexts
kubectl config get-contexts

# Switch context
kubectl config use-context do-nyc3-k8s-learning
```

### Quick Health Checks
```powershell
# Cluster info
kubectl cluster-info

# Node status
kubectl get nodes

# All resources
kubectl get all --all-namespaces

# System pods
kubectl get pods -n kube-system
```

---

## 🎉 Next Steps

Now that your environment is set up, you're ready to start learning!

**Proceed to**: [Project 1 - Hello Kubernetes](../project-01-hello-kubernetes/README.md)

---

## 💡 Tips for Success

1. **Take Notes**: Document commands that work for you
2. **Don't Rush**: Understand each concept before moving on
3. **Experiment**: Try variations of commands
4. **Use kubectl explain**: Built-in documentation
   ```powershell
   kubectl explain pods
   kubectl explain deployment.spec
   ```
5. **Join Communities**:
   - Kubernetes Slack: https://slack.k8s.io/
   - DigitalOcean Community: https://www.digitalocean.com/community

---

**Ready to deploy your first application?** → [Start Project 1](../project-01-hello-kubernetes/README.md)
