# Kubernetes Manifests for Hello Kubernetes

This directory contains Kubernetes manifest files for deploying the Hello Kubernetes application.

## Files

- **deployment.yaml** - Defines the Deployment resource
- **service.yaml** - Defines the LoadBalancer Service

## Quick Deployment

```bash
# Apply all manifests
kubectl apply -f .

# Or apply individually
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
```

## Manifest Details

### deployment.yaml

Creates a Deployment with:
- **3 replicas** for high availability
- **Rolling update strategy** for zero-downtime updates
- **Resource limits** to prevent resource exhaustion
- **Health checks** (liveness and readiness probes)
- **Labels** for organization and service discovery

### service.yaml

Creates a LoadBalancer Service with:
- **External IP** provided by DigitalOcean
- **Port 80** external (standard HTTP)
- **Port 3000** internal (application port)
- **Round-robin** load balancing algorithm
- **Small size** load balancer to minimize cost

## Verification

```bash
# Check deployment
kubectl get deployment hello-kubernetes

# Check pods
kubectl get pods -l app=hello-kubernetes

# Check service
kubectl get service hello-kubernetes

# Get external IP
kubectl get service hello-kubernetes -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

## Updating

### Scale Replicas

```bash
# Edit deployment.yaml, change replicas value
# Then apply:
kubectl apply -f deployment.yaml

# Or use kubectl scale:
kubectl scale deployment hello-kubernetes --replicas=5
```

### Update Image

```bash
# Edit deployment.yaml, change image
# Then apply:
kubectl apply -f deployment.yaml

# Or use kubectl set:
kubectl set image deployment/hello-kubernetes hello-app=node:18-alpine
```

### Rolling Update

When you apply changes to the deployment, Kubernetes automatically performs a rolling update:

```bash
# Watch the rollout
kubectl rollout status deployment/hello-kubernetes

# View rollout history
kubectl rollout history deployment/hello-kubernetes

# Rollback if needed
kubectl rollout undo deployment/hello-kubernetes
```

## Cleanup

```bash
# Delete all resources
kubectl delete -f .

# Or delete individually
kubectl delete -f service.yaml
kubectl delete -f deployment.yaml
```

## Advanced Configuration

### Using Custom Image

If you built and pushed your own image:

```yaml
# In deployment.yaml, change:
image: node:18-alpine

# To:
image: registry.digitalocean.com/your-registry/hello-kubernetes:1.0
```

### Environment Variables

Add environment variables in deployment.yaml:

```yaml
env:
- name: CUSTOM_VAR
  value: "custom-value"
```

### Resource Limits

Adjust resources based on your needs:

```yaml
resources:
  requests:
    memory: "128Mi"
    cpu: "200m"
  limits:
    memory: "256Mi"
    cpu: "500m"
```

### Health Check Configuration

Tune health checks:

```yaml
livenessProbe:
  httpGet:
    path: /health
    port: 3000
  initialDelaySeconds: 15
  periodSeconds: 20
  
readinessProbe:
  httpGet:
    path: /ready
    port: 3000
  initialDelaySeconds: 5
  periodSeconds: 10
```

## Troubleshooting

### Pods Not Starting

```bash
# Check pod events
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

### Service No External IP

```bash
# Check service status
kubectl describe service hello-kubernetes

# Wait for LoadBalancer provisioning (2-5 minutes)
kubectl get service hello-kubernetes --watch
```

### Connection Issues

```bash
# Test from within cluster
kubectl run test --image=busybox -it --rm -- wget -O- http://hello-kubernetes:80

# Port forward to test locally
kubectl port-forward service/hello-kubernetes 8080:80
# Then access http://localhost:8080
```

## Best Practices

1. **Always set resource limits** to prevent one pod from consuming all cluster resources
2. **Use health checks** to enable automatic recovery
3. **Use rolling updates** to avoid downtime during deployments
4. **Label everything** for better organization and querying
5. **Version your images** don't use `latest` tag in production

## Learn More

- [Kubernetes Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Kubernetes Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [DigitalOcean LoadBalancers](https://docs.digitalocean.com/products/kubernetes/how-to/add-load-balancers/)
