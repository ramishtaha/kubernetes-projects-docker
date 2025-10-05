# 🚀 Quick Start - Test Project 1 in 10 Minutes

This guide helps you quickly test if everything works before diving into the full learning path.

## ⚡ Prerequisites (5 minutes)

You need:
- [ ] DigitalOcean account with $200 credits
- [ ] Kubernetes cluster running (see [setup guide](./resources/setup-digitalocean.md))
- [ ] kubectl installed and configured
- [ ] PowerShell terminal

**Quick verify:**
```powershell
# This should show 2 nodes
kubectl get nodes
```

If that works, you're ready! 🎉

---

## 🎯 Deploy in 3 Commands (3 minutes)

### Option 1: Automated Script (Recommended)
```powershell
cd "c:\Users\ramishtaha\Desktop\kubernetes project\project-01-hello-kubernetes"
.\assets\scripts\deploy.ps1
```

That's it! The script will:
- ✅ Check prerequisites
- ✅ Deploy the application
- ✅ Create LoadBalancer
- ✅ Wait for external IP
- ✅ Test the endpoint

### Option 2: Manual Deployment
```powershell
cd "c:\Users\ramishtaha\Desktop\kubernetes project\project-01-hello-kubernetes"

# Deploy application
kubectl apply -f assets/manifests/deployment.yaml

# Create service
kubectl apply -f assets/manifests/service.yaml

# Get external IP (wait 2-3 minutes)
kubectl get service hello-kubernetes --watch
```

---

## ✅ Verify Deployment (1 minute)

### Automated Verification
```powershell
.\assets\scripts\verify.ps1
```

### Manual Verification
```powershell
# Check pods (should be 3 running)
kubectl get pods

# Check service (should have EXTERNAL-IP)
kubectl get service hello-kubernetes

# Get the external IP
$EXTERNAL_IP = kubectl get service hello-kubernetes -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

# Test in browser or:
Invoke-WebRequest -Uri "http://$EXTERNAL_IP" -UseBasicParsing
```

**Expected Response:**
```json
{
  "message": "Hello from Kubernetes!",
  "hostname": "hello-kubernetes-xxxxx-xxxxx",
  "timestamp": "2025-10-05T12:34:56.789Z",
  "version": "1.0",
  "requestCount": 1,
  "platform": "linux",
  "nodeVersion": "v18.x.x",
  "uptime": 123.45
}
```

---

## 🧪 Quick Tests (1 minute)

### Test Load Balancing
Refresh the URL multiple times and watch the hostname change:
```powershell
1..5 | ForEach-Object {
    $response = Invoke-WebRequest -Uri "http://$EXTERNAL_IP" | ConvertFrom-Json
    Write-Host "Request $_ - Pod: $($response.hostname)"
}
```

### Test Self-Healing
Delete a pod and watch Kubernetes recreate it:
```powershell
# Delete one pod
kubectl delete pod (kubectl get pods -l app=hello-kubernetes -o name | Select-Object -First 1)

# Watch it get recreated
kubectl get pods --watch
```

---

## 🧹 Cleanup (1 minute)

**IMPORTANT**: Always cleanup to save credits!

### Automated Cleanup
```powershell
.\assets\scripts\cleanup.ps1
```

### Manual Cleanup
```powershell
kubectl delete service hello-kubernetes
kubectl delete deployment hello-kubernetes
```

**Verify cleanup:**
```powershell
kubectl get all -l app=hello-kubernetes
# Should show: No resources found
```

---

## 🎉 Success!

If everything worked, you've successfully:
- ✅ Deployed your first Kubernetes application
- ✅ Exposed it with a LoadBalancer
- ✅ Tested load balancing
- ✅ Witnessed self-healing
- ✅ Cleaned up resources

**You're ready for the full learning path!**

---

## ❌ Troubleshooting Quick Fixes

### Pods not starting?
```powershell
kubectl describe pod <pod-name>
```
Look for errors in Events section.

### No external IP?
- Wait 3-5 minutes (LoadBalancer provisioning takes time)
- Check DigitalOcean dashboard: Networking → Load Balancers

### Can't access application?
```powershell
# Test with port forwarding
kubectl port-forward service/hello-kubernetes 8080:80
# Then open http://localhost:8080
```

### More issues?
See [Troubleshooting Guide](./resources/troubleshooting.md)

---

## 📚 What's Next?

### Ready to Learn?
1. Read [GETTING_STARTED.md](./GETTING_STARTED.md)
2. Follow [Project 1 Full Tutorial](./project-01-hello-kubernetes/README.md)
3. Explore and experiment!

### Want to Dive Deep?
- Explore the application code: `assets/app/server.js`
- Study the Kubernetes manifests: `assets/manifests/`
- Understand the scripts: `assets/scripts/`

### Continue Learning Path
- Project 2: Stateful Web Application
- Project 3: Multi-Tier Application
- And 7 more projects!

---

## 💡 Pro Tips

1. **Bookmark the kubectl cheatsheet**: [resources/kubectl-cheatsheet.md](./resources/kubectl-cheatsheet.md)

2. **Use the verify script often**:
   ```powershell
   .\assets\scripts\verify.ps1
   ```

3. **Monitor your credits**:
   ```powershell
   doctl balance get
   ```

4. **Always cleanup when done**:
   - Prevents unnecessary charges
   - Good habit for production work

---

**Questions?** Check the [troubleshooting guide](./resources/troubleshooting.md) or open an issue!

**Happy Learning! 🚀**
