# Harness Suite Header
# Change ID: ai-agent-enhancement-20260520-01
# Milestone: 1 - CI/CD Configuration
# Purpose: Electron release build script

param(
    [string]$Target = "all",
    [switch]$Publish
)

$ErrorActionPreference = "Stop"

Write-Host "=== BoostClaw AI Agent Release Build ===" -ForegroundColor Cyan
Write-Host "Target: $Target" -ForegroundColor Yellow
Write-Host "Publish: $Publish" -ForegroundColor Yellow

# Step 1: Clean build output
Write-Host "`n[1/4] Cleaning build output..." -ForegroundColor Green
if (Test-Path "dist") {
    Remove-Item -Recurse -Force "dist"
}

# Step 2: Install dependencies
Write-Host "`n[2/4] Installing dependencies..." -ForegroundColor Green
npm ci

# Step 3: Build
Write-Host "`n[3/4] Building application..." -ForegroundColor Green
npm run build

# Step 4: Package
Write-Host "`n[4/4] Packaging application..." -ForegroundColor Green

if ($Target -eq "all" -or $Target -eq "win") {
    Write-Host "  Building Windows package..." -ForegroundColor Yellow
    npm run release:win
}

if ($Target -eq "all" -or $Target -eq "mac") {
    Write-Host "  Building macOS package..." -ForegroundColor Yellow
    npm run release:mac
}

if ($Target -eq "all" -or $Target -eq "linux") {
    Write-Host "  Building Linux package..." -ForegroundColor Yellow
    npm run release:linux
}

Write-Host "`n=== Release Build Complete ===" -ForegroundColor Cyan
Write-Host "Output directory: release/" -ForegroundColor Green

if ($Publish) {
    Write-Host "`nPublishing to GitHub Releases..." -ForegroundColor Yellow
    # GitHub release is handled by CI/CD pipeline
    Write-Host "Note: Actual publishing should be done via GitHub Actions" -ForegroundColor Yellow
}
