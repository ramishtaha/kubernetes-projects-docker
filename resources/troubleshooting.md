# 🔧 Kubernetes Troubleshooting Guide

Common issues and solutions for the Kubernetes learning path projects.

## 📋 Table of Contents
- [Cluster Issues](#cluster-issues)
- [Pod Issues](#pod-issues)
- [Service Issues](#service-issues)
- [Storage Issues](#storage-issues)
- [Networking Issues](#networking-issues)
- [Image Issues](#image-issues)
- [Resource Issues](#resource-issues)
- [DigitalOcean Specific](#digitalocean-specific)

---

## Cluster Issues

### Cannot Connect to Cluster

**Symptoms:**
```
The connection to the server localhost:8080 was refused
```

**Solutions:**

1. **Check cluster status**:
   ```powershell
   doctl kubernetes cluster list
   ```

2. **Download kubeconfig**:
   ```powershell
   doctl kubernetes cluster kubeconfig save <cluster-name>
   ```

3. **Verify context**:
   ```powershell
   kubectl config current-context
   kubectl config use-context <context-name>
   ```

4. **Check kubeconfig file**:
   ```powershell
   $env:KUBECONFIG
   # Should be: C:\Users\<username>\.kube\config
   ```

### Nodes Not Ready

**Symptoms:**
```
NAME           STATUS     ROLES    AGE
node-1         NotReady   <none>   5m
```

**Diagnosis:**
```powershell
kubectl describe node <node-name>
kubectl get events --sort-by='.lastTimestamp'
```

**Solutions:**
- Wait 5-10 minutes for initialization
- Check DigitalOcean dashboard for node status
- Recreate node pool if persistently NotReady

---

## Pod Issues

### Pod Stuck in Pending

**Symptoms:**
```
NAME              READY   STATUS    RESTARTS   AGE
my-pod-xxx        0/1     Pending   0          5m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
```

**Common Causes:**

1. **Insufficient Resources**:
   ```
   Warning  FailedScheduling  pods "my-pod-xxx" failed to fit in any node
   ```
   **Solution**: Reduce resource requests or add nodes

2. **PersistentVolume Not Available**:
   ```
   Warning  FailedScheduling  persistentvolumeclaim "my-pvc" not found
   ```
   **Solution**: Check PVC status:
   ```powershell
   kubectl get pvc
   kubectl describe pvc <pvc-name>
   ```

3. **Node Selector Mismatch**:
   **Solution**: Remove or fix nodeSelector in pod spec

### Pod Stuck in ContainerCreating

**Symptoms:**
```
NAME              READY   STATUS              RESTARTS   AGE
my-pod-xxx        0/1     ContainerCreating   0          5m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
# Look at Events section
```

**Common Causes:**

1. **Image Pull Errors**:
   ```
   Failed to pull image "myimage:latest": rpc error
   ```
   **Solutions**:
   - Verify image exists
   - Check image name and tag
   - Check registry authentication
   - Use `imagePullSecrets` for private registries

2. **Volume Mount Issues**:
   ```
   Unable to mount volumes for pod
   ```
   **Solution**: Check PVC and storage class

3. **Network Plugin Issues**:
   **Solution**: Wait 2-3 minutes, check cluster networking

### Pod CrashLoopBackOff

**Symptoms:**
```
NAME              READY   STATUS             RESTARTS   AGE
my-pod-xxx        0/1     CrashLoopBackOff   5          3m
```

**Diagnosis:**
```powershell
# Check current logs
kubectl logs <pod-name>

# Check previous container logs
kubectl logs <pod-name> --previous

# Describe pod
kubectl describe pod <pod-name>
```

**Common Causes:**

1. **Application Error**:
   - Check logs for error messages
   - Verify application configuration
   - Check environment variables

2. **Failed Liveness Probe**:
   ```yaml
   # Adjust probe settings
   livenessProbe:
     initialDelaySeconds: 30  # Increase if app takes time to start
     periodSeconds: 10
     timeoutSeconds: 5
     failureThreshold: 3
   ```

3. **Missing Dependencies**:
   - Check ConfigMaps exist
   - Check Secrets exist
   - Verify volume mounts

### Pod Running but Not Ready

**Symptoms:**
```
NAME              READY   STATUS    RESTARTS   AGE
my-pod-xxx        0/1     Running   0          2m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
# Check Readiness probe failures
```

**Solutions:**
1. **Adjust readiness probe**:
   ```yaml
   readinessProbe:
     httpGet:
       path: /health  # Verify path is correct
       port: 8080     # Verify port is correct
     initialDelaySeconds: 10
   ```

2. **Check application health endpoint**:
   ```powershell
   kubectl port-forward <pod-name> 8080:8080
   # Test http://localhost:8080/health
   ```

---

## Service Issues

### Service Has No Endpoints

**Symptoms:**
```
NAME         TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)   AGE
my-service   ClusterIP   10.245.0.123    <none>        80/TCP    2m
```

But:
```powershell
kubectl get endpoints my-service
# Shows: <none>
```

**Diagnosis:**
```powershell
kubectl describe service my-service
kubectl get pods --show-labels
```

**Solutions:**

1. **Label Mismatch**:
   ```yaml
   # Service selector must match Pod labels
   # Service:
   selector:
     app: my-app
   
   # Pod:
   labels:
     app: my-app  # Must match!
   ```

2. **Pods Not Ready**:
   - Fix pod readiness issues first
   - Only Ready pods become endpoints

### LoadBalancer IP Stuck on Pending

**Symptoms:**
```
NAME         TYPE           EXTERNAL-IP   PORT(S)        AGE
my-service   LoadBalancer   <pending>     80:32000/TCP   10m
```

**Solutions:**

1. **Wait Longer**: LoadBalancer provisioning takes 2-5 minutes

2. **Check DigitalOcean Dashboard**:
   - Go to: Networking → Load Balancers
   - Look for new LoadBalancer

3. **Check for Errors**:
   ```powershell
   kubectl describe service my-service
   ```

4. **Recreate Service**:
   ```powershell
   kubectl delete service my-service
   kubectl apply -f service.yaml
   ```

5. **Check Cluster Region**: Ensure your region supports LoadBalancers

### Cannot Access Service

**Symptoms:**
- Can't access service from browser
- Connection timeout or refused

**Diagnosis Steps:**

1. **Verify External IP**:
   ```powershell
   kubectl get service my-service
   ```

2. **Check Pods**:
   ```powershell
   kubectl get pods -l app=my-app
   # All should be Running and Ready
   ```

3. **Check Endpoints**:
   ```powershell
   kubectl get endpoints my-service
   # Should show pod IPs
   ```

4. **Test from Inside Cluster**:
   ```powershell
   kubectl run test --image=busybox --rm -it -- wget -O- http://my-service
   ```

5. **Port Forward**:
   ```powershell
   kubectl port-forward service/my-service 8080:80
   # Test http://localhost:8080
   ```

**Solutions:**
- Fix pod issues first
- Verify service selector matches pod labels
- Check firewall/network security groups
- Verify correct port is being used

---

## Storage Issues

### PVC Stuck in Pending

**Symptoms:**
```
NAME      STATUS    VOLUME   CAPACITY   ACCESS MODES   STORAGECLASS   AGE
my-pvc    Pending                                      do-block-storage   5m
```

**Diagnosis:**
```powershell
kubectl describe pvc my-pvc
```

**Common Causes:**

1. **Storage Class Not Available**:
   ```powershell
   kubectl get storageclass
   ```
   **Solution**: Use correct storage class name

2. **Insufficient Storage**:
   **Solution**: Check DigitalOcean volume limits

3. **Access Mode Not Supported**:
   ```yaml
   # DigitalOcean block storage supports:
   accessModes:
     - ReadWriteOnce  # Single node access
   ```

### Volume Mount Failures

**Symptoms:**
```
MountVolume.SetUp failed: mount failed
```

**Solutions:**

1. **Check PVC exists and is Bound**:
   ```powershell
   kubectl get pvc
   ```

2. **Verify volume name in pod spec**:
   ```yaml
   volumes:
   - name: my-volume
     persistentVolumeClaim:
       claimName: my-pvc  # Must match PVC name
   ```

3. **Check volume mounts**:
   ```yaml
   volumeMounts:
   - name: my-volume  # Must match volumes[].name
     mountPath: /data
   ```

---

## Networking Issues

### DNS Resolution Failures

**Symptoms:**
```
nslookup: can't resolve 'my-service'
```

**Diagnosis:**
```powershell
# Check CoreDNS pods
kubectl get pods -n kube-system -l k8s-app=kube-dns

# Test DNS
kubectl run test --image=busybox --rm -it -- nslookup kubernetes
```

**Solutions:**
1. CoreDNS pods not running: Check cluster health
2. Service doesn't exist: Verify service name and namespace
3. Use FQDN: `my-service.my-namespace.svc.cluster.local`

### Pod-to-Pod Communication Fails

**Diagnosis:**
```powershell
# Get pod IP
kubectl get pod my-pod -o wide

# Test from another pod
kubectl run test --image=busybox --rm -it -- ping <pod-ip>
```

**Solutions:**
- Check network policies (may be blocking traffic)
- Verify pods are in same namespace or can route to each other
- Check if CNI plugin is working (Cilium on DOKS)

---

## Image Issues

### ImagePullBackOff

**Symptoms:**
```
NAME              READY   STATUS             RESTARTS   AGE
my-pod-xxx        0/1     ImagePullBackOff   0          2m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
# Look for "Failed to pull image" message
```

**Common Causes:**

1. **Image Doesn't Exist**:
   ```
   Failed to pull image "myapp:v1.0": not found
   ```
   **Solutions**:
   - Verify image name and tag
   - Check image exists in registry
   - Try pulling manually: `docker pull <image>`

2. **Authentication Required**:
   ```
   Failed to pull image: unauthorized
   ```
   **Solution**: Create and use imagePullSecret:
   ```powershell
   kubectl create secret docker-registry my-registry-secret `
     --docker-server=registry.digitalocean.com `
     --docker-username=<username> `
     --docker-password=<password> `
     --docker-email=<email>
   ```
   
   Then in pod spec:
   ```yaml
   spec:
     imagePullSecrets:
     - name: my-registry-secret
   ```

3. **Registry Unreachable**:
   - Check internet connectivity
   - Verify registry URL
   - Check firewall rules

### Wrong Image Version

**Symptoms:**
- App behaving unexpectedly
- Features missing

**Solutions:**
```powershell
# Check current image
kubectl get pod <pod-name> -o jsonpath='{.spec.containers[*].image}'

# Update image
kubectl set image deployment/<name> <container>=<new-image>

# Or edit deployment
kubectl edit deployment <name>
```

---

## Resource Issues

### Out of Memory (OOMKilled)

**Symptoms:**
```
NAME              READY   STATUS      RESTARTS   AGE
my-pod-xxx        0/1     OOMKilled   1          2m
```

**Diagnosis:**
```powershell
kubectl describe pod <pod-name>
# Look for: "Reason: OOMKilled"

# Check resource usage
kubectl top pod <pod-name>
```

**Solutions:**

1. **Increase memory limit**:
   ```yaml
   resources:
     limits:
       memory: "512Mi"  # Increase this
     requests:
       memory: "256Mi"
   ```

2. **Fix memory leak**: Check application logs

3. **Monitor usage**:
   ```powershell
   kubectl top pods --sort-by=memory
   ```

### CPU Throttling

**Symptoms:**
- Application slow
- High CPU usage

**Diagnosis:**
```powershell
kubectl top pod <pod-name>
```

**Solutions:**

1. **Increase CPU limit**:
   ```yaml
   resources:
     limits:
       cpu: "1000m"  # Increase
     requests:
       cpu: "500m"
   ```

2. **Scale horizontally**:
   ```powershell
   kubectl scale deployment <name> --replicas=5
   ```

---

## DigitalOcean Specific

### LoadBalancer Costs Increasing

**Issue**: LoadBalancers cost $12/month each

**Solutions:**
1. **Delete unused LoadBalancers**:
   ```powershell
   kubectl delete service <service-name>
   # Verify in DO dashboard
   ```

2. **Use Ingress** instead (single LoadBalancer for multiple services)

3. **Use NodePort** for development (no LoadBalancer)

### Running Out of Credits

**Monitor usage**:
```powershell
doctl balance get
```

**Cost-saving tips**:
1. Delete cluster when not using:
   ```powershell
   doctl kubernetes cluster delete <cluster-name>
   ```

2. Use smaller node sizes for learning

3. Always run cleanup scripts after projects

4. Delete unused volumes:
   ```powershell
   doctl compute volume list
   doctl compute volume delete <volume-id>
   ```

### Cluster Creation Fails

**Common causes**:
1. **Account not verified**: Check email
2. **Payment method issue**: Add/verify credit card
3. **Resource limits**: Contact DO support
4. **Region unavailable**: Try different region

**Debug**:
```powershell
doctl kubernetes cluster list
doctl account get
```

---

## General Debugging Workflow

### Step-by-Step Debugging Process

1. **Identify the Issue**:
   ```powershell
   kubectl get all
   kubectl get events --sort-by='.lastTimestamp'
   ```

2. **Check Resource Status**:
   ```powershell
   kubectl get pods
   kubectl get deployments
   kubectl get services
   ```

3. **Describe Resources**:
   ```powershell
   kubectl describe pod <pod-name>
   kubectl describe service <service-name>
   ```

4. **Check Logs**:
   ```powershell
   kubectl logs <pod-name>
   kubectl logs <pod-name> --previous  # Previous container
   kubectl logs -f <pod-name>  # Follow logs
   ```

5. **Interactive Debugging**:
   ```powershell
   kubectl exec -it <pod-name> -- /bin/sh
   # Run commands inside container
   ```

6. **Port Forwarding**:
   ```powershell
   kubectl port-forward <pod-name> 8080:80
   # Test locally
   ```

7. **Check Events**:
   ```powershell
   kubectl get events -n <namespace> --sort-by='.lastTimestamp'
   ```

---

## Useful Commands

### Quick Health Checks
```powershell
# Overall cluster health
kubectl get nodes
kubectl get pods --all-namespaces
kubectl get services --all-namespaces

# Events (recent issues)
kubectl get events --sort-by='.lastTimestamp' | Select-Object -Last 20

# Resource usage
kubectl top nodes
kubectl top pods --all-namespaces
```

### Deep Dive
```powershell
# Comprehensive pod info
kubectl describe pod <pod-name>

# All labels
kubectl get pods --show-labels

# Wide output
kubectl get pods -o wide
kubectl get services -o wide

# YAML output
kubectl get pod <pod-name> -o yaml
```

### Cleanup
```powershell
# Delete stuck pods
kubectl delete pod <pod-name> --force --grace-period=0

# Delete all in namespace
kubectl delete all --all -n <namespace>

# Delete namespace (careful!)
kubectl delete namespace <namespace>
```

---

## Getting Help

### Built-in Help
```powershell
# Command help
kubectl --help
kubectl <command> --help

# Resource documentation
kubectl explain pod
kubectl explain pod.spec
kubectl explain pod.spec.containers
```

### Online Resources
- [Kubernetes Official Docs](https://kubernetes.io/docs/)
- [kubectl Cheatsheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [DigitalOcean Kubernetes Docs](https://docs.digitalocean.com/products/kubernetes/)
- [Kubernetes Slack](https://slack.k8s.io/)

---

**Still stuck?** Open an issue on the GitHub repository with:
- Error messages
- Output of `kubectl describe`
- Output of `kubectl logs`
- Steps to reproduce

---

**Back to**: [Main README](../README.md) | [kubectl Cheatsheet](./kubectl-cheatsheet.md)
