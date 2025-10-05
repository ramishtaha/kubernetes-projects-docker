# PowerShell Script to Deploy Hello Kubernetes Application
# Project 1: Hello Kubernetes

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Hello Kubernetes - Automated Deployment Script" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

# Function to check if kubectl is available
function Test-Kubectl {
    try {
        kubectl version --client --short 2>$null | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Function to check cluster connectivity
function Test-ClusterConnection {
    try {
        kubectl cluster-info 2>$null | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Check prerequisites
Write-Host "[1/6] Checking prerequisites..." -ForegroundColor Yellow

if (-not (Test-Kubectl)) {
    Write-Host "❌ ERROR: kubectl is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install kubectl and try again." -ForegroundColor Red
    exit 1
}

if (-not (Test-ClusterConnection)) {
    Write-Host "❌ ERROR: Cannot connect to Kubernetes cluster" -ForegroundColor Red
    Write-Host "Please ensure your cluster is running and kubeconfig is configured." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Prerequisites check passed" -ForegroundColor Green
Write-Host ""

# Display cluster info
Write-Host "[2/6] Cluster Information:" -ForegroundColor Yellow
kubectl cluster-info | Select-String "Kubernetes"
$nodes = kubectl get nodes --no-headers | Measure-Object | Select-Object -ExpandProperty Count
Write-Host "Nodes: $nodes" -ForegroundColor White
Write-Host ""

# Deploy the application
Write-Host "[3/6] Deploying application..." -ForegroundColor Yellow

# Get script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$manifestsDir = Join-Path (Split-Path -Parent $scriptDir) "manifests"

# Apply deployment
Write-Host "  → Applying Deployment..." -ForegroundColor White
kubectl apply -f (Join-Path $manifestsDir "deployment.yaml")

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to create deployment" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Deployment created" -ForegroundColor Green
Write-Host ""

# Wait for deployment to be ready
Write-Host "[4/6] Waiting for pods to be ready (this may take 30-60 seconds)..." -ForegroundColor Yellow

$maxWaitTime = 120
$elapsed = 0
$interval = 5

while ($elapsed -lt $maxWaitTime) {
    $ready = kubectl get deployment hello-kubernetes -o jsonpath='{.status.readyReplicas}' 2>$null
    $desired = kubectl get deployment hello-kubernetes -o jsonpath='{.spec.replicas}' 2>$null
    
    if ($ready -eq $desired -and $ready -ne "") {
        Write-Host "✅ All $ready pods are ready!" -ForegroundColor Green
        break
    }
    
    Write-Host "  → Waiting... ($ready/$desired pods ready)" -ForegroundColor White
    Start-Sleep -Seconds $interval
    $elapsed += $interval
}

if ($elapsed -ge $maxWaitTime) {
    Write-Host "⚠️  Warning: Deployment did not become ready in time" -ForegroundColor Yellow
    Write-Host "  You can check status with: kubectl get pods" -ForegroundColor Yellow
}

Write-Host ""

# Display pod status
Write-Host "Pod Status:" -ForegroundColor White
kubectl get pods -l app=hello-kubernetes
Write-Host ""

# Apply service
Write-Host "[5/6] Creating LoadBalancer service..." -ForegroundColor Yellow
Write-Host "  → Applying Service..." -ForegroundColor White
kubectl apply -f (Join-Path $manifestsDir "service.yaml")

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to create service" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Service created" -ForegroundColor Green
Write-Host ""

# Wait for LoadBalancer IP
Write-Host "[6/6] Waiting for LoadBalancer external IP (this takes 2-5 minutes)..." -ForegroundColor Yellow
Write-Host "  ⏳ DigitalOcean is provisioning the load balancer..." -ForegroundColor White
Write-Host ""

$maxWaitTime = 300
$elapsed = 0
$interval = 10
$externalIP = ""

while ($elapsed -lt $maxWaitTime) {
    $externalIP = kubectl get service hello-kubernetes -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>$null
    
    if ($externalIP -ne "" -and $externalIP -ne $null) {
        Write-Host "✅ LoadBalancer IP assigned: $externalIP" -ForegroundColor Green
        break
    }
    
    $elapsed += $interval
    $remaining = $maxWaitTime - $elapsed
    Write-Host "  → Still waiting... ($remaining seconds remaining)" -ForegroundColor White
    Start-Sleep -Seconds $interval
}

Write-Host ""

if ($externalIP -eq "" -or $externalIP -eq $null) {
    Write-Host "⚠️  LoadBalancer IP not assigned yet" -ForegroundColor Yellow
    Write-Host "  Check status with: kubectl get service hello-kubernetes --watch" -ForegroundColor Yellow
    Write-Host ""
} else {
    # Test the application
    Write-Host "=" * 70 -ForegroundColor Cyan
    Write-Host "  🎉 Deployment Complete!" -ForegroundColor Green
    Write-Host "=" * 70 -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Application URL: " -NoNewline -ForegroundColor White
    Write-Host "http://$externalIP" -ForegroundColor Cyan
    Write-Host ""
    
    # Try to access the application
    Write-Host "Testing application endpoint..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5  # Give it a moment to be fully ready
    
    try {
        $response = Invoke-WebRequest -Uri "http://$externalIP" -UseBasicParsing -TimeoutSec 10
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ Application is responding!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Response:" -ForegroundColor White
            $response.Content | Write-Host -ForegroundColor White
        }
    } catch {
        Write-Host "⚠️  Application not responding yet, but deployment is complete" -ForegroundColor Yellow
        Write-Host "  It may take a few more moments for the service to be ready" -ForegroundColor Yellow
        Write-Host "  Try accessing http://$externalIP in your browser" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Useful Commands" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""
Write-Host "View pods:              " -NoNewline -ForegroundColor White
Write-Host "kubectl get pods" -ForegroundColor Cyan
Write-Host "View services:          " -NoNewline -ForegroundColor White
Write-Host "kubectl get services" -ForegroundColor Cyan
Write-Host "View pod logs:          " -NoNewline -ForegroundColor White
Write-Host "kubectl logs -l app=hello-kubernetes" -ForegroundColor Cyan
Write-Host "Scale deployment:       " -NoNewline -ForegroundColor White
Write-Host "kubectl scale deployment hello-kubernetes --replicas=5" -ForegroundColor Cyan
Write-Host "Delete all resources:   " -NoNewline -ForegroundColor White
Write-Host ".\assets\scripts\cleanup.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "💡 Remember to run cleanup.ps1 when you're done to save credits!" -ForegroundColor Yellow
Write-Host ""
