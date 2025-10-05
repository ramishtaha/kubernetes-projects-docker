# PowerShell Script to Clean Up Hello Kubernetes Resources
# Project 1: Hello Kubernetes

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Hello Kubernetes - Cleanup Script" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

Write-Host "⚠️  WARNING: This will delete all Hello Kubernetes resources!" -ForegroundColor Yellow
Write-Host ""
Write-Host "Resources to be deleted:" -ForegroundColor White
Write-Host "  - Deployment: hello-kubernetes" -ForegroundColor White
Write-Host "  - Service: hello-kubernetes (including LoadBalancer)" -ForegroundColor White
Write-Host "  - All associated Pods" -ForegroundColor White
Write-Host ""

# Ask for confirmation
$confirmation = Read-Host "Are you sure you want to continue? (yes/no)"

if ($confirmation -ne "yes") {
    Write-Host ""
    Write-Host "Cleanup cancelled." -ForegroundColor Yellow
    Write-Host ""
    exit 0
}

Write-Host ""
Write-Host "Starting cleanup..." -ForegroundColor Yellow
Write-Host ""

# Function to delete resource safely
function Remove-K8sResource {
    param($ResourceType, $ResourceName)
    
    try {
        $exists = kubectl get $ResourceType $ResourceName 2>$null
        if ($exists) {
            Write-Host "  → Deleting $ResourceType/$ResourceName..." -ForegroundColor White
            kubectl delete $ResourceType $ResourceName --wait=false
            return $true
        } else {
            Write-Host "  ℹ️  $ResourceType/$ResourceName not found (already deleted)" -ForegroundColor Gray
            return $false
        }
    } catch {
        Write-Host "  ⚠️  Failed to delete $ResourceType/$ResourceName" -ForegroundColor Yellow
        return $false
    }
}

# Step 1: Delete Service (this removes the LoadBalancer)
Write-Host "[1/3] Deleting Service (and LoadBalancer)..." -ForegroundColor Yellow

if (Remove-K8sResource "service" "hello-kubernetes") {
    Write-Host "✅ Service deletion initiated" -ForegroundColor Green
    Write-Host ""
    Write-Host "  ⏳ Waiting for LoadBalancer to be removed from DigitalOcean..." -ForegroundColor White
    Write-Host "  This is IMPORTANT to avoid ongoing charges!" -ForegroundColor Yellow
    Write-Host ""
    
    # Wait for service to be fully deleted
    $maxWait = 60
    $elapsed = 0
    $interval = 5
    
    while ($elapsed -lt $maxWait) {
        $exists = kubectl get service hello-kubernetes 2>$null
        if (-not $exists) {
            Write-Host "✅ Service and LoadBalancer fully removed!" -ForegroundColor Green
            break
        }
        Write-Host "  → Waiting for complete deletion... ($elapsed seconds)" -ForegroundColor White
        Start-Sleep -Seconds $interval
        $elapsed += $interval
    }
    
    if ($elapsed -ge $maxWait) {
        Write-Host "⚠️  Service deletion taking longer than expected" -ForegroundColor Yellow
        Write-Host "  Check DigitalOcean dashboard to ensure LoadBalancer is removed" -ForegroundColor Yellow
    }
} else {
    Write-Host "✅ Service already deleted" -ForegroundColor Green
}

Write-Host ""

# Step 2: Delete Deployment (this removes all Pods)
Write-Host "[2/3] Deleting Deployment (and all Pods)..." -ForegroundColor Yellow

if (Remove-K8sResource "deployment" "hello-kubernetes") {
    Write-Host "✅ Deployment deletion initiated" -ForegroundColor Green
    Write-Host ""
    
    # Wait for pods to terminate
    $maxWait = 45
    $elapsed = 0
    $interval = 3
    
    while ($elapsed -lt $maxWait) {
        $pods = kubectl get pods -l app=hello-kubernetes --no-headers 2>$null
        if (-not $pods) {
            Write-Host "✅ All pods terminated!" -ForegroundColor Green
            break
        }
        $podCount = ($pods | Measure-Object -Line).Lines
        Write-Host "  → Waiting for pods to terminate... ($podCount remaining)" -ForegroundColor White
        Start-Sleep -Seconds $interval
        $elapsed += $interval
    }
} else {
    Write-Host "✅ Deployment already deleted" -ForegroundColor Green
}

Write-Host ""

# Step 3: Verify cleanup
Write-Host "[3/3] Verifying cleanup..." -ForegroundColor Yellow

$remainingResources = $false

# Check for any remaining resources
$deployment = kubectl get deployment hello-kubernetes 2>$null
if ($deployment) {
    Write-Host "⚠️  Deployment still exists" -ForegroundColor Yellow
    $remainingResources = $true
}

$service = kubectl get service hello-kubernetes 2>$null
if ($service) {
    Write-Host "⚠️  Service still exists" -ForegroundColor Yellow
    $remainingResources = $true
}

$pods = kubectl get pods -l app=hello-kubernetes 2>$null
if ($pods) {
    Write-Host "⚠️  Some pods still exist (they may be terminating)" -ForegroundColor Yellow
    $remainingResources = $true
}

if (-not $remainingResources) {
    Write-Host "✅ All resources cleaned up successfully!" -ForegroundColor Green
}

Write-Host ""

# Final summary
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Cleanup Complete" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

if (-not $remainingResources) {
    Write-Host "🎉 Cleanup successful!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Resources have been removed:" -ForegroundColor White
    Write-Host "  ✅ Deployment deleted" -ForegroundColor Green
    Write-Host "  ✅ Service deleted" -ForegroundColor Green
    Write-Host "  ✅ LoadBalancer removed (no more charges!)" -ForegroundColor Green
    Write-Host "  ✅ All Pods terminated" -ForegroundColor Green
} else {
    Write-Host "⚠️  Cleanup completed with warnings" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Some resources may still be terminating." -ForegroundColor Yellow
    Write-Host "Check status in a few minutes:" -ForegroundColor Yellow
    Write-Host "  kubectl get all -l app=hello-kubernetes" -ForegroundColor White
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Important: Verify in DigitalOcean Dashboard" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""
Write-Host "To ensure no ongoing charges:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Login to DigitalOcean dashboard" -ForegroundColor White
Write-Host "2. Go to: Networking → Load Balancers" -ForegroundColor White
Write-Host "3. Verify 'hello-k8s-lb' is not listed" -ForegroundColor White
Write-Host "4. If it still exists, manually delete it" -ForegroundColor White
Write-Host ""
Write-Host "💡 Tip: If you're done with ALL projects, consider deleting the cluster:" -ForegroundColor Yellow
Write-Host "   doctl kubernetes cluster delete k8s-learning" -ForegroundColor White
Write-Host ""
Write-Host "Cost Savings:" -ForegroundColor Green
Write-Host "  - LoadBalancer: ~`$12/month saved" -ForegroundColor Green
Write-Host "  - Cluster (if deleted): ~`$72/month saved" -ForegroundColor Green
Write-Host ""
Write-Host "Ready for the next project? Check out Project 2!" -ForegroundColor Cyan
Write-Host ""
