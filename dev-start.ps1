#!/usr/bin/env pwsh
# ============================================================
# dev-start.ps1
# Starts the full local development environment:
#   1. Supabase (DB + Auth + Storage + Studio)
#   2. Edge Functions server (match-engine + notify-tutor)
#   3. Next.js web dev server
# ============================================================

$ROOT = Split-Path -Parent $MyInvocation.MyCommand.Path
$SUPABASE_DIR = "$ROOT\supabase"
$WEB_DIR = "$ROOT\web"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  TutorMatch — Local Dev Environment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# ── 1. Check Docker ──────────────────────────────────────────
Write-Host "[1/4] Checking Docker..." -ForegroundColor Yellow
try {
    docker ps | Out-Null
    Write-Host "      ✅ Docker is running." -ForegroundColor Green
} catch {
    Write-Host "      ❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

# ── 2. Start Supabase ────────────────────────────────────────
Write-Host "[2/4] Starting Supabase local stack..." -ForegroundColor Yellow
Push-Location $ROOT
supabase start
if ($LASTEXITCODE -ne 0) {
    Write-Host "      ❌ supabase start failed." -ForegroundColor Red
    Pop-Location
    exit 1
}
Write-Host "      ✅ Supabase running." -ForegroundColor Green

# Print connection info
Write-Host ""
supabase status
Write-Host ""

# ── 3. Serve Edge Functions ──────────────────────────────────
Write-Host "[3/4] Starting Edge Functions server..." -ForegroundColor Yellow
$edgeFnJob = Start-Process -FilePath "supabase" `
    -ArgumentList "functions", "serve", "--env-file", "$SUPABASE_DIR\functions\.env" `
    -PassThru -NoNewWindow
Write-Host "      ✅ Edge Functions → http://127.0.0.1:54321/functions/v1/" -ForegroundColor Green
Write-Host "         - match-engine" -ForegroundColor DarkGray
Write-Host "         - notify-tutor" -ForegroundColor DarkGray

# ── 4. Install web deps if needed, then start Next.js ────────
Write-Host "[4/4] Starting Next.js web server..." -ForegroundColor Yellow
Push-Location $WEB_DIR

if (-not (Test-Path "node_modules")) {
    Write-Host "      Installing npm dependencies..." -ForegroundColor DarkYellow
    npm install
}

$webJob = Start-Process -FilePath "npm" `
    -ArgumentList "run", "dev" `
    -PassThru -NoNewWindow
Pop-Location
Pop-Location

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  All services started!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "  🌐 Web (Student Portal) → http://localhost:3000/request" -ForegroundColor White
Write-Host "  🗄️  Supabase Studio     → http://127.0.0.1:54323" -ForegroundColor White
Write-Host "  📧 Inbucket (email)    → http://127.0.0.1:54324" -ForegroundColor White
Write-Host "  🔌 REST API            → http://127.0.0.1:54321" -ForegroundColor White
Write-Host "  ⚡ Edge Functions      → http://127.0.0.1:54321/functions/v1/" -ForegroundColor White
Write-Host ""
Write-Host "  Test accounts:" -ForegroundColor DarkGray
Write-Host "    Tutor  → tutor@test.com   / password123" -ForegroundColor DarkGray
Write-Host "    Student→ student@test.com / password123" -ForegroundColor DarkGray
Write-Host ""
Write-Host "  Press Ctrl+C to stop." -ForegroundColor DarkGray
Write-Host ""

# Keep script alive until Ctrl+C
try {
    while ($true) { Start-Sleep -Seconds 5 }
} finally {
    Write-Host "Stopping services..." -ForegroundColor Yellow
    if ($edgeFnJob) { Stop-Process -Id $edgeFnJob.Id -Force -ErrorAction SilentlyContinue }
    if ($webJob)    { Stop-Process -Id $webJob.Id    -Force -ErrorAction SilentlyContinue }
    supabase stop
    Write-Host "Done." -ForegroundColor Green
}
