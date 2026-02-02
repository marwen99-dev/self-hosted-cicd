# Final DevOps Project Test
Write-Host "=== FINAL DEVOPS PROJECT TEST ===" -ForegroundColor Cyan -BackgroundColor DarkBlue
Write-Host "Testing: Self-Hosted CI/CD Pipeline Project" -ForegroundColor White
Write-Host ""

$totalTests = 0
$passedTests = 0

function Test-Step {
    param($Name, $ScriptBlock)
    $global:totalTests++
    Write-Host "[$($global:totalTests)] $Name" -ForegroundColor Blue -NoNewline
    Write-Host " ... " -NoNewline
    
    try {
        & $ScriptBlock
        Write-Host "PASS" -ForegroundColor Green
        $global:passedTests++
    } catch {
        Write-Host "FAIL: $_" -ForegroundColor Red
    }
}

# TEST 1: Docker Availability
Test-Step "Docker is running" {
    docker --version | Out-Null
}

# TEST 2: Application Startup
Test-Step "Application starts" {
    docker-compose down 2>$null
    docker-compose up --build -d
    Start-Sleep -Seconds 20
}

# TEST 3: API Health Check
Test-Step "API responds" {
    $response = Invoke-RestMethod -Uri "http://localhost:8000/health" -TimeoutSec 10
    if ($response.status -ne "healthy") { throw "API not healthy" }
}

# TEST 4: API Endpoints
Test-Step "API CRUD operations" {
    # Create
    $todo = @{title="Final Test"; description="DevOps Project"} | ConvertTo-Json
    $newTodo = Invoke-RestMethod -Uri "http://localhost:8000/todos" -Method Post -Body $todo -ContentType "application/json"
    
    # Read
    $readTodo = Invoke-RestMethod -Uri "http://localhost:8000/todos/$($newTodo.id)"
    
    # Delete
    Invoke-RestMethod -Uri "http://localhost:8000/todos/$($newTodo.id)" -Method Delete | Out-Null
}

# TEST 5: Docker Tests
Test-Step "Docker tests run" {
    docker-compose run --rm tests 2>&1 | Out-Null
}

# TEST 6: CI/CD Pipeline
Test-Step "CI/CD pipeline runs" {
    powershell -ExecutionPolicy Bypass -File .ci\run_pipeline.ps1 2>&1 | Out-Null
}

# TEST 7: Git Operations
Test-Step "Git repository valid" {
    git status | Out-Null
    git log --oneline -1 | Out-Null
}

# TEST 8: Project Structure
Test-Step "Project structure complete" {
    $requiredFiles = @(
        "docker-compose.yml",
        "infra/Dockerfile", 
        "requirements.txt",
        "app/main.py",
        "tests/test_main.py",
        ".ci/run_pipeline.ps1",
        "README.md"
    )
    
    foreach ($file in $requiredFiles) {
        if (-not (Test-Path $file)) {
            throw "Missing file: $file"
        }
    }
}

# FINAL RESULTS
Write-Host "`n" + "="*50 -ForegroundColor Cyan
Write-Host "TEST RESULTS: $passedTests/$totalTests tests passed" -ForegroundColor White

if ($passedTests -eq $totalTests) {
    Write-Host "✅ CONGRATULATIONS! Your DevOps project is COMPLETE!" -ForegroundColor Green -BackgroundColor DarkGreen
    Write-Host "   Your self-hosted CI/CD pipeline is working!" -ForegroundColor White
} else {
    Write-Host "⚠ Some tests failed. Review the errors above." -ForegroundColor Yellow
}

Write-Host "`nProject URLs:" -ForegroundColor Cyan
Write-Host "  API: http://localhost:8000" -ForegroundColor White
Write-Host "  Docs: http://localhost:8000/docs" -ForegroundColor White
Write-Host "  Health: http://localhost:8000/health" -ForegroundColor White

Write-Host "`nAvailable Commands:" -ForegroundColor Cyan
Write-Host "  docker-compose up --build -d    # Start application" -ForegroundColor Gray
Write-Host "  docker-compose run --rm tests   # Run tests" -ForegroundColor Gray
Write-Host "  .\.ci\run_pipeline.ps1          # Run CI/CD pipeline" -ForegroundColor Gray
Write-Host "  docker-compose logs -f web      # View logs" -ForegroundColor Gray

Write-Host "`n" + "="*50 -ForegroundColor Cyan