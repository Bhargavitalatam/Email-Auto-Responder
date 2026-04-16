Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Local AI Email Auto-Responder Setup" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# Check for Docker
if (!(Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Host "[ERROR] Docker is not installed or not in PATH. Please install Docker Desktop." -ForegroundColor Red
    exit 1
}

# Start containers
Write-Host "[1/3] Starting Docker containers..." -ForegroundColor Yellow
docker-compose up -d

# Wait for Ollama to be ready
Write-Host "[2/3] Waiting for Ollama service to stabilize..." -ForegroundColor Yellow
$retries = 0
while ($retries -lt 12) {
    try {
        $check = docker exec ollama_responder ollama --version 2>$null
        if ($check) { break }
    } catch {}
    Start-Sleep -Seconds 5
    $retries++
}

# Pull Llama 3 model
Write-Host "[3/3] Monitoring Llama 3 model pull..." -ForegroundColor Yellow
docker wait ollama_puller | Out-Null

# Verify Model Availability
Write-Host "`n[Verification] Checking Ollama API for models..." -ForegroundColor Cyan
try {
    $response = Invoke-RestMethod -Uri "http://localhost:11434/api/tags" -Method Get
    $model = $response.models | Where-Object { $_.name -like "*llama3:8b*" }
    
    if ($model) {
        Write-Host "SUCCESS: llama3:8b is verified and ready for inference." -ForegroundColor Green
    } else {
        Write-Host "WARNING: llama3:8b not found in API. Attempting manual pull..." -ForegroundColor Yellow
        docker exec ollama_responder ollama pull llama3:8b
    }
} catch {
    Write-Host "ERROR: Could not connect to Ollama API." -ForegroundColor Red
}

Write-Host "`nSuccessfully Setup!" -ForegroundColor Green
Write-Host "------------------------------------------------"
Write-Host "n8n Dashboard:  http://localhost:5678"
Write-Host "Ollama API:     http://localhost:11434"
Write-Host "------------------------------------------------"
Write-Host "Next Step: Import 'workflow.json' into n8n."


