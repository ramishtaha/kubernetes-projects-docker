# PowerShell Script to Verify Hello Kubernetes Deployment
# Project 1: Hello Kubernetes

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Hello Kubernetes - Verification Script" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

# Function to check status
function Test-ResourceExists {
    param($ResourceType, $ResourceName)
    try {
        kubectl get $ResourceType $ResourceName 2>$null | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Verification counters
$passed = 0
$failed = 0
$warnings = 0

# Check 1: Deployment exists
Write-Host "[1/8] Checking Deployment..." -ForegroundColor Yellow
if (Test-ResourceExists "deployment" "hello-kubernetes") {
    $replicas = kubectl get deployment hello-kubernetes -o jsonpath='{.spec.replicas}'
    $ready = kubectl get deployment hello-kubernetes -o jsonpath='{.status.readyReplicas}'
    
    if ($ready -eq $replicas) {
        Write-Host "✅ Deployment exists and all $ready/$replicas pods are ready" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "⚠️  Deployment exists but only $ready/$replicas pods are ready" -ForegroundColor Yellow
        $warnings++
    }
} else {
    Write-Host "❌ Deployment not found" -ForegroundColor Red
    $failed++
}
Write-Host ""

# Check 2: Pods are running
Write-Host "[2/8] Checking Pods..." -ForegroundColor Yellow
$pods = kubectl get pods -l app=hello-kubernetes -o json | ConvertFrom-Json
$podCount = $pods.items.Count

if ($podCount -gt 0) {
    $runningPods = ($pods.items | Where-Object { $_.status.phase -eq "Running" }).Count
    Write-Host "Found $podCount pods, $runningPods running" -ForegroundColor White
    
    if ($runningPods -eq $podCount) {
        Write-Host "✅ All pods are running" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "⚠️  Some pods are not running" -ForegroundColor Yellow
        $warnings++
    }
    
    # Show pod details
    kubectl get pods -l app=hello-kubernetes
} else {
    Write-Host "❌ No pods found" -ForegroundColor Red
    $failed++
}
Write-Host ""

# Check 3: Service exists
Write-Host "[3/8] Checking Service..." -ForegroundColor Yellow
if (Test-ResourceExists "service" "hello-kubernetes") {
    $serviceType = kubectl get service hello-kubernetes -o jsonpath='{.spec.type}'
    Write-Host "✅ Service exists (Type: $serviceType)" -ForegroundColor Green
    $passed++
} else {
    Write-Host "❌ Service not found" -ForegroundColor Red
    $failed++
}
Write-Host ""

# Check 4: External IP assigned
Write-Host "[4/8] Checking External IP..." -ForegroundColor Yellow
$externalIP = kubectl get service hello-kubernetes -o jsonpath='{.status.loadBalancer.ingress[0].ip}'

if ($externalIP -ne "" -and $externalIP -ne $null) {
    Write-Host "✅ External IP assigned: $externalIP" -ForegroundColor Green
    $passed++
} else {
    Write-Host "⚠️  External IP not assigned yet (LoadBalancer provisioning may still be in progress)" -ForegroundColor Yellow
    Write-Host "  Wait a few minutes and check: kubectl get service hello-kubernetes" -ForegroundColor Yellow
    $warnings++
}
Write-Host ""

# Check 5: Endpoints exist
Write-Host "[5/8] Checking Service Endpoints..." -ForegroundColor Yellow
$endpoints = kubectl get endpoints hello-kubernetes -o jsonpath='{.subsets[*].addresses[*].ip}'

if ($endpoints -ne "" -and $endpoints -ne $null) {
    $endpointCount = ($endpoints -split " ").Count
    Write-Host "✅ Service has $endpointCount endpoint(s)" -ForegroundColor Green
    $passed++
} else {
    Write-Host "❌ No endpoints found (Pods may not be ready)" -ForegroundColor Red
    $failed++
}
Write-Host ""

# Check 6: Application health check
Write-Host "[6/8] Testing Application Endpoint..." -ForegroundColor Yellow

if ($externalIP -ne "" -and $externalIP -ne $null) {
    try {
        $response = Invoke-WebRequest -Uri "http://$externalIP" -UseBasicParsing -TimeoutSec 10
        
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ Application is responding (HTTP 200)" -ForegroundColor Green
            $passed++
            
            # Parse and display response
            $json = $response.Content | ConvertFrom-Json
            Write-Host ""
            Write-Host "  Response Details:" -ForegroundColor White
            Write-Host "  - Message: $($json.message)" -ForegroundColor White
            Write-Host "  - Hostname: $($json.hostname)" -ForegroundColor White
            Write-Host "  - Version: $($json.version)" -ForegroundColor White
        } else {
            Write-Host "⚠️  Application responded with HTTP $($response.StatusCode)" -ForegroundColor Yellow
            $warnings++
        }
    } catch {
        Write-Host "❌ Cannot reach application: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
} else {
    Write-Host "⚠️  Skipping (no external IP)" -ForegroundColor Yellow
    $warnings++
}
Write-Host ""

# Check 7: Load balancing test
Write-Host "[7/8] Testing Load Balancing..." -ForegroundColor Yellow

if ($externalIP -ne "" -and $externalIP -ne $null) {
    try {
        $hostnames = @()
        
        Write-Host "  Making 10 requests to check load distribution..." -ForegroundColor White
        
        for ($i = 1; $i -le 10; $i++) {
            try {
                $response = Invoke-WebRequest -Uri "http://$externalIP" -UseBasicParsing -TimeoutSec 5
                $json = $response.Content | ConvertFrom-Json
                $hostnames += $json.hostname
            } catch {
                # Ignore individual failures
            }
            Start-Sleep -Milliseconds 200
        }
        
        $uniqueHosts = $hostnames | Select-Object -Unique
        
        if ($uniqueHosts.Count -gt 1) {
            Write-Host "✅ Load balancing is working! Traffic distributed across $($uniqueHosts.Count) pods" -ForegroundColor Green
            $passed++
            
            Write-Host ""
            Write-Host "  Unique hostnames served:" -ForegroundColor White
            $uniqueHosts | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
        } else {
            Write-Host "⚠️  All requests went to same pod (only 1 unique hostname)" -ForegroundColor Yellow
            Write-Host "  This might be expected with few replicas or session affinity" -ForegroundColor Yellow
            $warnings++
        }
    } catch {
        Write-Host "⚠️  Could not complete load balancing test: $($_.Exception.Message)" -ForegroundColor Yellow
        $warnings++
    }
} else {
    Write-Host "⚠️  Skipping (no external IP)" -ForegroundColor Yellow
    $warnings++
}
Write-Host ""

# Check 8: Resource usage
Write-Host "[8/8] Checking Resource Usage..." -ForegroundColor Yellow
try {
    kubectl top pods -l app=hello-kubernetes --no-headers 2>$null | Out-Null
    Write-Host "✅ Resource metrics available" -ForegroundColor Green
    Write-Host ""
    kubectl top pods -l app=hello-kubernetes
    $passed++
} catch {
    Write-Host "⚠️  Resource metrics not available (metrics-server may not be installed)" -ForegroundColor Yellow
    Write-Host "  This is normal for basic clusters" -ForegroundColor Yellow
    $warnings++
}
Write-Host ""

# Summary
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Verification Summary" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

$total = $passed + $failed + $warnings

Write-Host "✅ Passed:   $passed" -ForegroundColor Green
Write-Host "⚠️  Warnings: $warnings" -ForegroundColor Yellow
Write-Host "❌ Failed:   $failed" -ForegroundColor Red
Write-Host ""

if ($failed -eq 0 -and $warnings -eq 0) {
    Write-Host "🎉 Perfect! All checks passed!" -ForegroundColor Green
} elseif ($failed -eq 0) {
    Write-Host "✅ Deployment is healthy (some warnings are normal)" -ForegroundColor Green
} else {
    Write-Host "❌ Some checks failed. Please review the output above." -ForegroundColor Red
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Quick Commands" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

if ($externalIP -ne "" -and $externalIP -ne $null) {
    Write-Host "Access application:     " -NoNewline -ForegroundColor White
    Write-Host "http://$externalIP" -ForegroundColor Cyan
}

Write-Host "View all resources:     " -NoNewline -ForegroundColor White
Write-Host "kubectl get all -l app=hello-kubernetes" -ForegroundColor Cyan
Write-Host "View pod logs:          " -NoNewline -ForegroundColor White
Write-Host "kubectl logs -l app=hello-kubernetes --tail=50" -ForegroundColor Cyan
Write-Host "Describe deployment:    " -NoNewline -ForegroundColor White
Write-Host "kubectl describe deployment hello-kubernetes" -ForegroundColor Cyan
Write-Host "Watch pods:             " -NoNewline -ForegroundColor White
Write-Host "kubectl get pods -l app=hello-kubernetes --watch" -ForegroundColor Cyan
Write-Host ""

# Exit code
if ($failed -gt 0) {
    exit 1
} else {
    exit 0
}
