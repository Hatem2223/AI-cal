#!/usr/bin/env pwsh
# Quick Netlify Deployment Script for XGBoost Calories Prediction
# Prerequisites: Git, Node.js/npm, GitHub account

param(
    [string]$GitHubUrl = "",
    [switch]$Help
)

if ($Help) {
    Write-Host @"
XGBoost Calories Prediction - Netlify Deployment Helper

Usage:
  .\deploy-netlify.ps1 -GitHubUrl "https://github.com/YOUR_USERNAME/repo"
  .\deploy-netlify.ps1                    # Interactive mode

Prerequisites:
  - Git installed: https://git-scm.com/download/win
  - Node.js installed: https://nodejs.org/
  - GitHub account: https://github.com
  - Netlify account: https://netlify.com (free)

What this script does:
  1. Initializes Git repository
  2. Commits project files
  3. Pushes to GitHub
  4. Provides Netlify deployment instructions

"@
    exit
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Netlify Deployment - XGBoost Prediction" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

$hasGit = $null -ne (Get-Command git -ErrorAction SilentlyContinue)
$hasNode = $null -ne (Get-Command node -ErrorAction SilentlyContinue)

if (-not $hasGit) {
    Write-Host "✗ Git not found. Install from https://git-scm.com/download/win" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Git found" -ForegroundColor Green

if (-not $hasNode) {
    Write-Host "✗ Node.js not found. Install from https://nodejs.org/" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Node.js found" -ForegroundColor Green

# Get GitHub URL if not provided
if (-not $GitHubUrl) {
    Write-Host ""
    $GitHubUrl = Read-Host "Enter your GitHub repository URL (e.g., https://github.com/username/repo)"
}

if (-not $GitHubUrl -or $GitHubUrl -eq "") {
    Write-Host "✗ GitHub URL is required" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Step 1: Initialize Git repository..." -ForegroundColor Yellow

$projectDir = Get-Location
if (Test-Path .git) {
    Write-Host "✓ Git repository already initialized" -ForegroundColor Green
} else {
    git init
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Failed to initialize git" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Git repository initialized" -ForegroundColor Green
}

Write-Host ""
Write-Host "Step 2: Configure Git..." -ForegroundColor Yellow

# Configure git user (optional)
$gitUser = git config user.name
if (-not $gitUser) {
    $userName = Read-Host "Enter your name for Git commits"
    $userEmail = Read-Host "Enter your email for Git commits"
    git config user.name $userName
    git config user.email $userEmail
}
Write-Host "✓ Git configured" -ForegroundColor Green

Write-Host ""
Write-Host "Step 3: Add and commit files..." -ForegroundColor Yellow

git add .
git commit -m "Initial commit: XGBoost Calories Prediction - Ready for Netlify"
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠ No changes to commit (repository may already be up to date)" -ForegroundColor Yellow
}
Write-Host "✓ Files committed" -ForegroundColor Green

Write-Host ""
Write-Host "Step 4: Add GitHub remote..." -ForegroundColor Yellow

$remoteExists = git config --get remote.origin.url
if ($remoteExists) {
    Write-Host "✓ Remote already configured: $remoteExists" -ForegroundColor Green
} else {
    git remote add origin $GitHubUrl
    Write-Host "✓ Remote added" -ForegroundColor Green
}

Write-Host ""
Write-Host "Step 5: Push to GitHub..." -ForegroundColor Yellow

git branch -M main
git push -u origin main

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠ Push failed. Make sure:" -ForegroundColor Yellow
    Write-Host "  1. Repository exists at: $GitHubUrl"
    Write-Host "  2. You have write access"
    Write-Host "  3. You authenticated with GitHub"
    exit 1
}
Write-Host "✓ Pushed to GitHub" -ForegroundColor Green

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host "Next Steps - Deploy to Netlify" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "1. Go to https://app.netlify.com" -ForegroundColor Yellow
Write-Host "2. Click 'New site from Git'" -ForegroundColor Yellow
Write-Host "3. Connect GitHub and select your repository" -ForegroundColor Yellow
Write-Host "4. Build settings (should auto-detect):" -ForegroundColor Yellow
Write-Host "   Build command: pip install -r requirements.txt" -ForegroundColor Gray
Write-Host "   Publish directory: netlify" -ForegroundColor Gray
Write-Host "   Functions directory: netlify/functions" -ForegroundColor Gray
Write-Host "5. Click 'Deploy site'" -ForegroundColor Yellow
Write-Host ""
Write-Host "Your site will be live in 2-3 minutes!" -ForegroundColor Green
Write-Host ""
Write-Host "For more details, see NETLIFY_DEPLOY.md" -ForegroundColor Cyan
