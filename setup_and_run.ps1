<#
.SYNOPSIS
    ZenithHR Enterprise Platform - Automated Windows Setup & Launch Script
.DESCRIPTION
    Clones frontend and backend repositories, configures environment templates (.env),
    installs dependencies using 'uv' (Python) and 'pnpm' (Node.js), and starts both servers.
.NOTES
    Author: adithyagenie <adithyagenie@gmail.com>
    Repository: https://github.com/wd-prj/zenithhr-runner
#>

[CmdletBinding()]
param (
    [string]$TargetDir = (Get-Location).Path,
    [switch]$SkipClone,
    [switch]$SkipInstall
)

# Set UTF-8 Output Encoding
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

function Write-ZenithHeader {
    Clear-Host
    Write-Host "==========================================================================" -ForegroundColor Cyan
    Write-Host "         ZenithHR Enterprise Leave & PTO Orchestration Platform           " -ForegroundColor White
    Write-Host "            Automated Local Setup & Runner (uv + pnpm Engine)             " -ForegroundColor DarkCyan
    Write-Host "==========================================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Test-CommandExists {
    param ([string]$Command)
    $exists = (Get-Command $Command -ErrorAction SilentlyContinue)
    return ($null -ne $exists)
}

Write-ZenithHeader

# 1. Verify Prerequisites & Package Managers
Write-Host "[1/6] Checking system prerequisites (Git, uv, Node.js, pnpm)..." -ForegroundColor Yellow

if (-not (Test-CommandExists "git")) {
    Write-Error "Git is not installed or not in your PATH. Please install Git: https://git-scm.com/download/win"
    exit 1
}
Write-Host "  ✓ Git detected" -ForegroundColor Green

# Check and install Astral 'uv'
if (-not (Test-CommandExists "uv")) {
    Write-Host "  -> Installing 'uv' (Astral Python Package Manager)..." -ForegroundColor Cyan
    try {
        powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","User") + ";" + [System.Environment]::GetEnvironmentVariable("Path","Machine")
    } catch {
        Write-Warning "Could not auto-install uv via standalone script."
    }
}

if (-not (Test-CommandExists "uv")) {
    Write-Error "'uv' is required for backend dependency management. Please install uv: https://docs.astral.sh/uv/getting-started/installation/"
    exit 1
}
Write-Host "  ✓ Astral 'uv' detected" -ForegroundColor Green

# Check Node.js
if (-not (Test-CommandExists "node")) {
    Write-Error "Node.js (v18+) is not installed. Please install Node.js: https://nodejs.org/"
    exit 1
}
Write-Host "  ✓ Node.js detected" -ForegroundColor Green

# Check and install pnpm
if (-not (Test-CommandExists "pnpm")) {
    Write-Host "  -> Installing 'pnpm' package manager..." -ForegroundColor Cyan
    npm install -g pnpm --silent
}
Write-Host "  ✓ 'pnpm' detected" -ForegroundColor Green
Write-Host ""

# 2. Target Directory & Repository Cloning
$backendDir = Join-Path $TargetDir "backend"
$frontendDir = Join-Path $TargetDir "frontend"

if (-not $SkipClone) {
    Write-Host "[2/6] Checking repositories in: $TargetDir" -ForegroundColor Yellow

    if (-not (Test-Path $backendDir)) {
        Write-Host "  -> Cloning backend repository..." -ForegroundColor Cyan
        git clone https://github.com/wd-prj/backend.git $backendDir
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to clone backend repository."
            exit 1
        }
    } else {
        Write-Host "  ✓ Backend directory already exists ($backendDir)" -ForegroundColor Gray
    }

    if (-not (Test-Path $frontendDir)) {
        Write-Host "  -> Cloning frontend repository..." -ForegroundColor Cyan
        git clone https://github.com/wd-prj/frontend.git $frontendDir
        if ($LASTEXITCODE -ne 0) {
            Write-Error "Failed to clone frontend repository."
            exit 1
        }
    } else {
        Write-Host "  ✓ Frontend directory already exists ($frontendDir)" -ForegroundColor Gray
    }
    Write-Host ""
}

# 3. Environment Variables Configuration (.env)
Write-Host "[3/6] Setting up environment configuration files..." -ForegroundColor Yellow

$backendEnvFile = Join-Path $backendDir ".env"
if (-not (Test-Path $backendEnvFile)) {
    Write-Host "  -> Creating default backend .env template..." -ForegroundColor Cyan
    $backendEnvContent = @"
# =================================================================
# ZenithHR Backend Environment Configuration
# =================================================================

# Database Connection (Supabase PostgreSQL / Local Postgres)
DATABASE_URL=postgresql+psycopg://postgres:your_password@your_db_host:5432/postgres

# Security & JWT
SECRET_KEY=zenith-enterprise-secure-jwt-production-token-2026
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440

# Bootstrap HR Admin Credentials
BOOTSTRAP_ADMIN_EMAIL=admin@zenithhr.com
BOOTSTRAP_ADMIN_PASSWORD=ZenithAdmin2026!

# Email Delivery (Resend Provider)
EMAIL_PROVIDER=resend
RESEND_API_KEY=your_resend_api_key_here
EMAIL_FROM=ZenithHR <onboarding@resend.dev>
APP_URL=http://localhost:3000
INVITATION_EXPIRE_HOURS=48

# AI & LLM Provider Configuration
# Set to 'mock' for instant deterministic local execution, or 'openai' with a valid key
LLM_PROVIDER=mock
LLM_MODEL=mimo-v2.5-free
LLM_BASE_URL=https://opencode.ai/zen/v1
LLM_API_KEY=
LLM_TEMPERATURE=0.0
"@
    Set-Content -Path $backendEnvFile -Value $backendEnvContent -Encoding UTF8
    Write-Host "  ✓ Backend .env created at: $backendEnvFile" -ForegroundColor Green
} else {
    Write-Host "  ✓ Backend .env already present." -ForegroundColor Gray
}

$frontendEnvFile = Join-Path $frontendDir ".env.local"
if (-not (Test-Path $frontendEnvFile)) {
    Write-Host "  -> Creating default frontend .env.local..." -ForegroundColor Cyan
    $frontendEnvContent = @"
# ZenithHR Frontend Local API Endpoint
NEXT_PUBLIC_API_URL=http://localhost:8000/api/v1
"@
    Set-Content -Path $frontendEnvFile -Value $frontendEnvContent -Encoding UTF8
    Write-Host "  ✓ Frontend .env.local created at: $frontendEnvFile" -ForegroundColor Green
} else {
    Write-Host "  ✓ Frontend .env.local already present." -ForegroundColor Gray
}
Write-Host ""

# 4. Backend Dependencies Setup via Astral 'uv'
if (-not $SkipInstall) {
    Write-Host "[4/6] Installing backend dependencies using 'uv sync'..." -ForegroundColor Yellow
    Push-Location $backendDir
    uv sync
    Write-Host "  ✓ Backend environment synchronized via 'uv'." -ForegroundColor Green
    Pop-Location
    Write-Host ""

    # 5. Frontend Dependencies Setup via 'pnpm'
    Write-Host "[5/6] Installing frontend dependencies using 'pnpm install'..." -ForegroundColor Yellow
    Push-Location $frontendDir
    pnpm install --silent
    Write-Host "  ✓ Frontend packages installed successfully via 'pnpm'." -ForegroundColor Green
    Pop-Location
    Write-Host ""
}

# 6. Launch Application Servers
Write-Host "[6/6] Launching ZenithHR Application Servers..." -ForegroundColor Yellow
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host "  Backend API:      http://localhost:8000  (Docs: http://localhost:8000/docs)" -ForegroundColor White
Write-Host "  Frontend Web App: http://localhost:3000" -ForegroundColor White
Write-Host "  Bootstrap Admin:  admin@zenithhr.com / ZenithAdmin2026!" -ForegroundColor White
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host ""

# Start backend using 'uv run uvicorn'
$backendCmd = "cd `"$backendDir`"; uv run uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload"

# Start frontend using 'pnpm dev'
$frontendCmd = "cd `"$frontendDir`"; pnpm dev --port 3000"

Write-Host "Starting Backend Server via 'uv' in a new PowerShell window..." -ForegroundColor Cyan
Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", "Write-Host '--- ZenithHR Backend Server (Port 8000) [uv] ---' -ForegroundColor Cyan; $backendCmd"

Write-Host "Starting Frontend Server via 'pnpm' in a new PowerShell window..." -ForegroundColor Cyan
Start-Process powershell.exe -ArgumentList "-NoExit", "-Command", "Write-Host '--- ZenithHR Frontend Server (Port 3000) [pnpm] ---' -ForegroundColor Green; $frontendCmd"

Start-Sleep -Seconds 3
Write-Host ""
Write-Host "Opening web browser at http://localhost:3000..." -ForegroundColor Green
Start-Process "http://localhost:3000"

Write-Host ""
Write-Host "✓ All services launched successfully via uv & pnpm!" -ForegroundColor Green
Write-Host "Press any key to exit this installer..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
