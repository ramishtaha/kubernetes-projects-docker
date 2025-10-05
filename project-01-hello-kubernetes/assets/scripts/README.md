# Hello Kubernetes - Scripts

This directory contains automation scripts for deploying, verifying, and cleaning up the Hello Kubernetes application.

## Scripts

### 🚀 deploy.ps1
Automated deployment script that:
- Checks prerequisites (kubectl, cluster connectivity)
- Deploys the application
- Creates the LoadBalancer service
- Waits for everything to be ready
- Tests the application endpoint

**Usage:**
```powershell
.\deploy.ps1
```

### ✅ verify.ps1
Comprehensive verification script that:
- Checks deployment status
- Verifies pods are running
- Tests service and endpoints
- Tests application HTTP endpoint
- Validates load balancing
- Shows resource usage

**Usage:**
```powershell
.\verify.ps1
```

### 🧹 cleanup.ps1
Cleanup script that:
- Deletes all project resources
- Removes LoadBalancer (stops charges!)
- Verifies complete cleanup
- Provides DigitalOcean dashboard verification steps

**Usage:**
```powershell
.\cleanup.ps1
```

## Running Scripts

### From Project Root
```powershell
# Deploy
.\assets\scripts\deploy.ps1

# Verify
.\assets\scripts\verify.ps1

# Cleanup
.\assets\scripts\cleanup.ps1
```

### From Scripts Directory
```powershell
cd assets\scripts

# Deploy
.\deploy.ps1

# Verify
.\verify.ps1

# Cleanup
.\cleanup.ps1
```

## Typical Workflow

```powershell
# 1. Deploy the application
.\assets\scripts\deploy.ps1

# 2. Wait for deployment to complete

# 3. Verify everything is working
.\assets\scripts\verify.ps1

# 4. Experiment and learn!
# - Access the application in your browser
# - Scale the deployment
# - View logs
# - Test load balancing

# 5. When done, cleanup resources
.\assets\scripts\cleanup.ps1
```

## Troubleshooting Scripts

### Permission Issues

If you get execution policy errors:

```powershell
# Check current policy
Get-ExecutionPolicy

# Set policy for current user (recommended)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or run with bypass (one-time)
powershell.exe -ExecutionPolicy Bypass -File .\deploy.ps1
```

### Script Not Found

Make sure you're in the correct directory:

```powershell
# Check current location
Get-Location

# Navigate to project root
cd "c:\Users\ramishtaha\Desktop\kubernetes project\project-01-hello-kubernetes"

# Then run scripts
.\assets\scripts\deploy.ps1
```

### kubectl Not Found

Ensure kubectl is in your PATH:

```powershell
# Test kubectl
kubectl version --client

# If not found, add to PATH or specify full path in script
```

## Manual Alternative

If you prefer to run commands manually instead of using scripts:

```powershell
# Deploy
kubectl apply -f assets/manifests/deployment.yaml
kubectl apply -f assets/manifests/service.yaml

# Check status
kubectl get all -l app=hello-kubernetes

# Get external IP
kubectl get service hello-kubernetes

# Cleanup
kubectl delete -f assets/manifests/
```

## Script Features

### Error Handling
All scripts include:
- Prerequisite checks
- Error detection
- Graceful failure messages
- Exit codes (0 = success, 1 = failure)

### Progress Indicators
Scripts show:
- Step numbers
- Progress messages
- Colored output (✅ Green for success, ❌ Red for errors, ⚠️ Yellow for warnings)
- Time estimates

### Wait Logic
Scripts intelligently wait for:
- Pods to become ready
- LoadBalancer IP assignment
- Resource deletion
- Avoid unnecessary waiting

## Best Practices

1. **Always verify after deployment**
   ```powershell
   .\deploy.ps1
   .\verify.ps1
   ```

2. **Always cleanup when done**
   ```powershell
   .\cleanup.ps1
   ```

3. **Check DigitalOcean dashboard** after cleanup to ensure LoadBalancer is removed

4. **Keep scripts up to date** if you modify manifests

## Customization

Feel free to modify these scripts for your needs:

### Example: Change replica count during deployment

Edit `deploy.ps1` and add:
```powershell
# After deployment creation
kubectl scale deployment hello-kubernetes --replicas=5
```

### Example: Add custom verification checks

Edit `verify.ps1` and add your own tests:
```powershell
# Check for specific label
$label = kubectl get pods -l app=hello-kubernetes,version=v1
```

## Learn More

- [PowerShell Documentation](https://docs.microsoft.com/powershell/)
- [kubectl Reference](https://kubernetes.io/docs/reference/kubectl/)
- [Kubernetes Scripting Best Practices](https://kubernetes.io/docs/tasks/tools/)
