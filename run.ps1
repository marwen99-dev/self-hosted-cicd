# DevOps Project Commands - PowerShell Version
param(
    [string]$Command = "help"
)

function Show-Help {
    Write-Host "DevOps Project Commands" -ForegroundColor Green
    Write-Host "========================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Usage: powershell -ExecutionPolicy Bypass -File run.ps1 [command]"
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  help     - Show this help"
    Write-Host "  install  - Install Python dependencies"
    Write-Host "  test     - Run tests locally"
    Write-Host "  test-docker - Run tests in Docker"
    Write-Host "  build    - Build Docker image"
    Write-Host "  run      - Run application locally"
    Write-Host "  logs     - View application logs"
    Write-Host "  stop     - Stop application"
    Write-Host "  pipeline - Run full CI/CD pipeline"
    Write-Host "  clean    - Clean up Docker resources"
    Write-Host "  status   - Show current deployment status"
}

function Install-Dependencies {
    Write-Host "Installing Python dependencies..." -ForegroundColor Blue
    py -m pip install -r requirements.txt
}

function Run-Tests {
    Write-Host "Running tests..." -ForegroundColor Blue
    py -m pytest tests/ -v --tb=short
}

function Run-TestsDocker {
    Write-Host "Running tests in Docker..." -ForegroundColor Blue
    docker-compose run --rm tests
}

function Build-Image {
    Write-Host "Building Docker image..." -ForegroundColor Blue
    docker build -f infra/Dockerfile -t todo-api:latest .
}

function Run-Application {
    Write-Host "Starting application..." -ForegroundColor Blue
    docker-compose up --build -d
    Write-Host "Application running at http://localhost:8000" -ForegroundColor Green
    Write-Host "Health check: http://localhost:8000/health" -ForegroundColor Green
}

function Show-Logs {
    Write-Host "Showing logs..." -ForegroundColor Blue
    docker-compose logs -f web
}

function Stop-Application {
    Write-Host "Stopping application..." -ForegroundColor Blue
    docker-compose down
}

function Run-Pipeline {
    Write-Host "Running CI/CD pipeline..." -ForegroundColor Blue
    powershell -ExecutionPolicy Bypass -File .ci\run_pipeline.ps1
}

function Clean-Docker {
    Write-Host "Cleaning Docker resources..." -ForegroundColor Blue
    docker-compose down -v
    docker system prune -f
}

function Show-Status {
    Write-Host "=== Current Status ===" -ForegroundColor Green
    Write-Host "Git branch: $(git branch --show-current)" -ForegroundColor Cyan
    Write-Host "Git commit: $(git rev-parse --short HEAD)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Docker containers:" -ForegroundColor Green
    docker ps --filter "name=todo" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# Main command dispatcher
switch ($Command) {
    "help" { Show-Help }
    "install" { Install-Dependencies }
    "test" { Run-Tests }
    "test-docker" { Run-TestsDocker }
    "build" { Build-Image }
    "run" { Run-Application }
    "logs" { Show-Logs }
    "stop" { Stop-Application }
    "pipeline" { Run-Pipeline }
    "clean" { Clean-Docker }
    "status" { Show-Status }
    default {
        Write-Host "Unknown command: $Command" -ForegroundColor Red
        Show-Help
    }
}