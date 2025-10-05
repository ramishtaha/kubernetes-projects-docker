# 📘 kubectl Cheatsheet for Kubernetes Learners

Quick reference guide for essential kubectl commands. Bookmark this page and refer to it as you work through the projects!

## 🔍 Table of Contents
- [Basic Syntax](#basic-syntax)
- [Cluster Information](#cluster-information)
- [Working with Contexts](#working-with-contexts)
- [Pods](#pods)
- [Deployments](#deployments)
- [Services](#services)
- [ConfigMaps & Secrets](#configmaps--secrets)
- [Persistent Volumes](#persistent-volumes)
- [Namespaces](#namespaces)
- [Logs & Debugging](#logs--debugging)
- [Resource Management](#resource-management)
- [Advanced Operations](#advanced-operations)

---

## Basic Syntax

```bash
kubectl [command] [TYPE] [NAME] [flags]
```

**Components:**
- `command`: Action (get, create, delete, etc.)
- `TYPE`: Resource type (pod, deployment, service, etc.)
- `NAME`: Resource name (optional, omit for all)
- `flags`: Options (--namespace, --watch, etc.)

**Common Patterns:**
```powershell
# Get all resources of a type
kubectl get <resource-type>

# Get specific resource
kubectl get <resource-type> <name>

# Get with more details
kubectl get <resource-type> <name> -o wide

# Get in YAML format
kubectl get <resource-type> <name> -o yaml

# Get in JSON format
kubectl get <resource-type> <name> -o json

# Describe (detailed info)
kubectl describe <resource-type> <name>
```

---

## Cluster Information

```powershell
# View cluster information
kubectl cluster-info

# View cluster configuration
kubectl config view

# List all nodes in cluster
kubectl get nodes

# Node details with more info
kubectl get nodes -o wide

# Detailed node information
kubectl describe node <node-name>

# Check API server version
kubectl version

# List all API resources
kubectl api-resources

# List all API versions
kubectl api-versions
```

---

## Working with Contexts

**Contexts** define which cluster kubectl talks to.

```powershell
# Show current context
kubectl config current-context

# List all contexts
kubectl config get-contexts

# Switch to different context
kubectl config use-context <context-name>

# Set default namespace for current context
kubectl config set-context --current --namespace=<namespace>

# View kubeconfig file location
$env:KUBECONFIG
# Default: C:\Users\<username>\.kube\config
```

---

## Pods

Pods are the smallest deployable units in Kubernetes.

### Viewing Pods
```powershell
# List all pods in current namespace
kubectl get pods

# List pods in all namespaces
kubectl get pods --all-namespaces
kubectl get pods -A  # Short form

# List pods with more details
kubectl get pods -o wide

# Watch pods in real-time
kubectl get pods --watch
kubectl get pods -w  # Short form

# Filter by label
kubectl get pods -l app=nginx
kubectl get pods --selector=app=nginx
```

### Pod Details
```powershell
# Describe a pod (shows events, conditions, etc.)
kubectl describe pod <pod-name>

# Get pod in YAML format
kubectl get pod <pod-name> -o yaml

# Get pod in JSON format
kubectl get pod <pod-name> -o json
```

### Creating Pods
```powershell
# Create from YAML file
kubectl apply -f pod.yaml

# Create a simple pod imperatively
kubectl run nginx --image=nginx:latest

# Create pod and expose port
kubectl run nginx --image=nginx --port=80
```

### Deleting Pods
```powershell
# Delete specific pod
kubectl delete pod <pod-name>

# Delete using YAML file
kubectl delete -f pod.yaml

# Delete all pods with label
kubectl delete pods -l app=nginx

# Force delete (use with caution)
kubectl delete pod <pod-name> --force --grace-period=0
```

### Interacting with Pods
```powershell
# Execute command in pod
kubectl exec <pod-name> -- <command>

# Interactive shell
kubectl exec -it <pod-name> -- /bin/bash
kubectl exec -it <pod-name> -- /bin/sh  # If bash not available

# Execute in specific container (multi-container pod)
kubectl exec -it <pod-name> -c <container-name> -- /bin/bash

# Copy files to/from pod
kubectl cp <local-file> <pod-name>:/path/in/pod
kubectl cp <pod-name>:/path/in/pod <local-file>
```

---

## Deployments

Deployments manage ReplicaSets and provide declarative updates.

### Viewing Deployments
```powershell
# List all deployments
kubectl get deployments
kubectl get deploy  # Short form

# Watch deployments
kubectl get deployments --watch

# Deployment details
kubectl describe deployment <deployment-name>
```

### Creating Deployments
```powershell
# Create from YAML
kubectl apply -f deployment.yaml

# Create imperatively
kubectl create deployment nginx --image=nginx:latest

# Create with replicas
kubectl create deployment nginx --image=nginx --replicas=3
```

### Scaling Deployments
```powershell
# Scale to specific number of replicas
kubectl scale deployment <deployment-name> --replicas=5

# Auto-scale based on CPU
kubectl autoscale deployment <deployment-name> --min=2 --max=10 --cpu-percent=80
```

### Updating Deployments
```powershell
# Update image
kubectl set image deployment/<deployment-name> <container-name>=<new-image>

# Example
kubectl set image deployment/nginx nginx=nginx:1.21

# Edit deployment directly
kubectl edit deployment <deployment-name>

# Apply changes from file
kubectl apply -f deployment.yaml
```

### Rollout Management
```powershell
# Check rollout status
kubectl rollout status deployment/<deployment-name>

# View rollout history
kubectl rollout history deployment/<deployment-name>

# Rollback to previous version
kubectl rollout undo deployment/<deployment-name>

# Rollback to specific revision
kubectl rollout undo deployment/<deployment-name> --to-revision=2

# Pause rollout
kubectl rollout pause deployment/<deployment-name>

# Resume rollout
kubectl rollout resume deployment/<deployment-name>

# Restart deployment (recreate pods)
kubectl rollout restart deployment/<deployment-name>
```

### Deleting Deployments
```powershell
# Delete deployment
kubectl delete deployment <deployment-name>

# Delete from file
kubectl delete -f deployment.yaml
```

---

## Services

Services expose applications running in pods.

### Viewing Services
```powershell
# List all services
kubectl get services
kubectl get svc  # Short form

# Service details
kubectl describe service <service-name>

# Get service endpoints
kubectl get endpoints <service-name>
```

### Creating Services
```powershell
# Create from YAML
kubectl apply -f service.yaml

# Expose deployment as service
kubectl expose deployment <deployment-name> --port=80 --target-port=8080

# Create LoadBalancer service
kubectl expose deployment <deployment-name> --type=LoadBalancer --port=80

# Create NodePort service
kubectl expose deployment <deployment-name> --type=NodePort --port=80
```

### Service Types
```powershell
# ClusterIP (default - internal only)
kubectl expose deployment nginx --port=80 --type=ClusterIP

# NodePort (accessible on node IP:port)
kubectl expose deployment nginx --port=80 --type=NodePort

# LoadBalancer (external load balancer)
kubectl expose deployment nginx --port=80 --type=LoadBalancer
```

### Deleting Services
```powershell
# Delete service
kubectl delete service <service-name>

# Delete from file
kubectl delete -f service.yaml
```

---

## ConfigMaps & Secrets

### ConfigMaps

```powershell
# Create from literal values
kubectl create configmap <name> --from-literal=key1=value1 --from-literal=key2=value2

# Create from file
kubectl create configmap <name> --from-file=<file-path>

# Create from directory
kubectl create configmap <name> --from-file=<directory-path>

# Create from YAML
kubectl apply -f configmap.yaml

# List ConfigMaps
kubectl get configmaps
kubectl get cm  # Short form

# View ConfigMap
kubectl describe configmap <name>
kubectl get configmap <name> -o yaml

# Delete ConfigMap
kubectl delete configmap <name>
```

### Secrets

```powershell
# Create from literal values
kubectl create secret generic <name> --from-literal=username=admin --from-literal=password=secret

# Create from file
kubectl create secret generic <name> --from-file=<file-path>

# Create TLS secret
kubectl create secret tls <name> --cert=<cert-file> --key=<key-file>

# Create Docker registry secret
kubectl create secret docker-registry <name> `
  --docker-server=<server> `
  --docker-username=<username> `
  --docker-password=<password> `
  --docker-email=<email>

# List secrets
kubectl get secrets

# View secret (base64 encoded)
kubectl get secret <name> -o yaml

# Decode secret value
kubectl get secret <name> -o jsonpath='{.data.password}' | base64 -d
# Windows PowerShell:
[System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String((kubectl get secret <name> -o jsonpath='{.data.password}')))

# Delete secret
kubectl delete secret <name>
```

---

## Persistent Volumes

### PersistentVolume (PV)
```powershell
# List PVs
kubectl get persistentvolumes
kubectl get pv  # Short form

# PV details
kubectl describe pv <pv-name>

# Create from YAML
kubectl apply -f pv.yaml

# Delete PV
kubectl delete pv <pv-name>
```

### PersistentVolumeClaim (PVC)
```powershell
# List PVCs
kubectl get persistentvolumeclaims
kubectl get pvc  # Short form

# PVC details
kubectl describe pvc <pvc-name>

# Create from YAML
kubectl apply -f pvc.yaml

# Delete PVC
kubectl delete pvc <pvc-name>
```

### StorageClass
```powershell
# List storage classes
kubectl get storageclasses
kubectl get sc  # Short form

# StorageClass details
kubectl describe sc <storage-class-name>
```

---

## Namespaces

Namespaces provide isolation for resources.

```powershell
# List all namespaces
kubectl get namespaces
kubectl get ns  # Short form

# Create namespace
kubectl create namespace <namespace-name>

# Delete namespace (deletes all resources in it!)
kubectl delete namespace <namespace-name>

# Set default namespace for current context
kubectl config set-context --current --namespace=<namespace-name>

# Get resources in specific namespace
kubectl get pods -n <namespace-name>
kubectl get pods --namespace=<namespace-name>

# Get resources in all namespaces
kubectl get pods --all-namespaces
kubectl get pods -A  # Short form
```

---

## Logs & Debugging

### Viewing Logs
```powershell
# Get logs from pod
kubectl logs <pod-name>

# Follow logs (like tail -f)
kubectl logs -f <pod-name>

# Logs from specific container in pod
kubectl logs <pod-name> -c <container-name>

# Previous container logs (after crash)
kubectl logs <pod-name> --previous

# Last N lines
kubectl logs <pod-name> --tail=100

# Logs since specific time
kubectl logs <pod-name> --since=1h
kubectl logs <pod-name> --since=10m
```

### Debugging
```powershell
# Describe resource (shows events)
kubectl describe <resource-type> <name>

# Get events
kubectl get events
kubectl get events --sort-by='.lastTimestamp'

# Get events in specific namespace
kubectl get events -n <namespace>

# Port forwarding (access pod locally)
kubectl port-forward <pod-name> <local-port>:<pod-port>
kubectl port-forward pod/nginx 8080:80

# Port forward service
kubectl port-forward service/<service-name> 8080:80

# Check resource usage
kubectl top nodes
kubectl top pods

# Run temporary debug pod
kubectl run debug --image=busybox --rm -it --restart=Never -- /bin/sh
```

---

## Resource Management

### Creating Resources
```powershell
# Apply (create or update)
kubectl apply -f <file.yaml>

# Apply entire directory
kubectl apply -f <directory>/

# Apply from URL
kubectl apply -f https://example.com/manifest.yaml

# Create (fails if exists)
kubectl create -f <file.yaml>

# Create from stdin
cat file.yaml | kubectl apply -f -
```

### Updating Resources
```powershell
# Edit resource interactively
kubectl edit <resource-type> <name>

# Replace resource
kubectl replace -f <file.yaml>

# Patch resource (partial update)
kubectl patch <resource-type> <name> -p '<json-patch>'

# Example patch
kubectl patch deployment nginx -p '{"spec":{"replicas":5}}'
```

### Deleting Resources
```powershell
# Delete by name
kubectl delete <resource-type> <name>

# Delete from file
kubectl delete -f <file.yaml>

# Delete all resources of type
kubectl delete <resource-type> --all

# Delete with label selector
kubectl delete pods -l app=nginx

# Delete namespace and all resources
kubectl delete namespace <namespace-name>
```

### Labels & Annotations
```powershell
# Show labels
kubectl get pods --show-labels

# Add label
kubectl label pods <pod-name> env=production

# Update label (overwrite)
kubectl label pods <pod-name> env=staging --overwrite

# Remove label
kubectl label pods <pod-name> env-

# Filter by label
kubectl get pods -l env=production
kubectl get pods -l 'env in (production,staging)'
kubectl get pods -l env!=production
```

---

## Advanced Operations

### Resource Quotas
```powershell
# Get resource quotas
kubectl get resourcequotas
kubectl get quota  # Short form

# Describe quota
kubectl describe quota <quota-name>
```

### Network Policies
```powershell
# Get network policies
kubectl get networkpolicies
kubectl get netpol  # Short form

# Describe network policy
kubectl describe networkpolicy <policy-name>
```

### YAML/JSON Manipulation
```powershell
# Get specific field (JSONPath)
kubectl get pods <pod-name> -o jsonpath='{.spec.containers[0].image}'

# Get multiple fields
kubectl get pods -o custom-columns=NAME:.metadata.name,IMAGE:.spec.containers[0].image

# Output as JSON
kubectl get pod <pod-name> -o json | jq '.spec'

# Dry run (test without creating)
kubectl apply -f deployment.yaml --dry-run=client
kubectl apply -f deployment.yaml --dry-run=server
```

### Explain Resources
```powershell
# Explain resource type
kubectl explain pods

# Explain nested fields
kubectl explain pod.spec
kubectl explain pod.spec.containers

# Recursive explanation
kubectl explain pod.spec --recursive
```

### Chaining Commands
```powershell
# Get all pod names
kubectl get pods -o name

# Delete all pods with label
kubectl get pods -l app=test -o name | ForEach-Object { kubectl delete $_ }

# Restart all deployments in namespace
kubectl get deployments -o name | ForEach-Object { kubectl rollout restart $_ }
```

---

## 📋 Quick Reference Card

### Most Used Commands
```powershell
# Get resources
kubectl get pods
kubectl get deployments
kubectl get services
kubectl get all

# Describe
kubectl describe pod <name>

# Logs
kubectl logs <pod-name>
kubectl logs -f <pod-name>

# Execute
kubectl exec -it <pod-name> -- /bin/bash

# Apply
kubectl apply -f <file.yaml>

# Delete
kubectl delete -f <file.yaml>
kubectl delete pod <name>

# Port forward
kubectl port-forward <pod-name> 8080:80
```

### Output Formats
```powershell
-o wide          # More details
-o yaml          # YAML format
-o json          # JSON format
-o name          # Resource name only
--show-labels    # Show labels
--watch          # Watch for changes
```

### Common Flags
```powershell
-n, --namespace=<name>    # Specific namespace
-A, --all-namespaces      # All namespaces
-l, --selector=<label>    # Label selector
-f, --filename=<file>     # File or directory
--dry-run=client          # Test without creating
--force                   # Force operation
--grace-period=0          # Immediate termination
```

---

## 💡 Pro Tips

1. **Use Aliases** (add to PowerShell profile):
   ```powershell
   Set-Alias k kubectl
   function kgp { kubectl get pods @args }
   function kgs { kubectl get services @args }
   function kgd { kubectl get deployments @args }
   ```

2. **Enable kubectl autocompletion** (PowerShell):
   ```powershell
   kubectl completion powershell | Out-String | Invoke-Expression
   ```

3. **Use `--dry-run` before applying**:
   ```powershell
   kubectl apply -f deployment.yaml --dry-run=client -o yaml
   ```

4. **Combine with jq for JSON parsing**:
   ```powershell
   kubectl get pods -o json | jq '.items[].metadata.name'
   ```

5. **Watch multiple resources**:
   ```powershell
   kubectl get pods,services,deployments --watch
   ```

---

## 🔗 Additional Resources

- **Official kubectl Reference**: https://kubernetes.io/docs/reference/kubectl/
- **kubectl Cheat Sheet**: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- **JSONPath Guide**: https://kubernetes.io/docs/reference/kubectl/jsonpath/

---

**Need help?** Use built-in help:
```powershell
kubectl --help
kubectl <command> --help
kubectl explain <resource>
```

**Back to**: [Main README](../README.md) | [DigitalOcean Setup](./setup-digitalocean.md)
