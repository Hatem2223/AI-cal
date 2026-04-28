#!/usr/bin/env pwsh
# XGBoost Calories Prediction - Automated Deployment Script
# Prerequisites: Azure CLI, Docker Desktop, and Azure CLI authentication (az login)

param(
    [string]$Location = "westus",
    [string]$ResourceGroupName = "xgboost-calories-rg-$(Get-Random -Minimum 100000 -Maximum 999999)",
    [string]$RegistryName = "",
    [string]$SkipDocker = $false
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "XGBoost Calories Prediction Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

# Check Azure CLI
try {
    az --version | Out-Null
    Write-Host "✓ Azure CLI found" -ForegroundColor Green
} catch {
    Write-Host "✗ Azure CLI not found. Please install it first." -ForegroundColor Red
    exit 1
}

# Check Docker (optional, only if not skipping)
if (-not $SkipDocker) {
    try {
        docker --version | Out-Null
        Write-Host "✓ Docker found" -ForegroundColor Green
    } catch {
        Write-Host "✗ Docker not found. Please install Docker Desktop." -ForegroundColor Red
        exit 1
    }
}

# Check Azure login
$account = az account show 2>$null
if (-not $account) {
    Write-Host "✗ Not logged into Azure. Running 'az login'..." -ForegroundColor Yellow
    az login
}

$accountInfo = az account show --query '{id: id, name: name}' -o json | ConvertFrom-Json
Write-Host "✓ Logged in as: $($accountInfo.name)" -ForegroundColor Green
Write-Host ""

# Set up variables
if (-not $RegistryName) {
    $RegistryName = "caloriesprednw$(Get-Random -Minimum 1000 -Maximum 9999)"
}

$ImageName = "calories-api:latest"
$ContainerAppName = "calories-pred-app"
$LogAnalyticsName = "calories-logs"

Write-Host "Configuration:" -ForegroundColor Cyan
Write-Host "  Resource Group: $ResourceGroupName"
Write-Host "  Location: $Location"
Write-Host "  Registry: $RegistryName"
Write-Host "  Container App: $ContainerAppName"
Write-Host ""

# Step 1: Create Resource Group
Write-Host "Step 1: Creating resource group..." -ForegroundColor Yellow
az group create --name $ResourceGroupName --location $Location | Out-Null
Write-Host "✓ Resource group created" -ForegroundColor Green

# Step 2: Create Container Registry
Write-Host "Step 2: Creating container registry..." -ForegroundColor Yellow
az acr create --resource-group $ResourceGroupName `
  --name $RegistryName --sku Basic | Out-Null
Write-Host "✓ Container registry created" -ForegroundColor Green

$LoginServer = az acr show --name $RegistryName --query loginServer -o tsv
$ImageUri = "$LoginServer/$ImageName"
Write-Host "  Registry URL: $LoginServer" -ForegroundColor Gray

# Step 3: Build and Push Docker Image
if (-not $SkipDocker) {
    Write-Host "Step 3: Building and pushing Docker image..." -ForegroundColor Yellow
    
    # Login to ACR
    az acr login --name $RegistryName
    Write-Host "✓ Logged in to registry" -ForegroundColor Green
    
    # Build image
    docker build -t $ImageUri .
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Docker build failed" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Docker image built" -ForegroundColor Green
    
    # Push image
    docker push $ImageUri
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Docker push failed" -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ Docker image pushed to registry" -ForegroundColor Green
} else {
    Write-Host "Step 3: Skipping Docker build (as requested)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Deployment Summary:" -ForegroundColor Cyan
Write-Host "  Resource Group: $ResourceGroupName"
Write-Host "  Container Registry: $RegistryName"
Write-Host "  Image URI: $ImageUri"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. If you skipped Docker, build and push the image manually:"
Write-Host "   docker build -t $ImageUri ."
Write-Host "   docker push $ImageUri"
Write-Host ""
Write-Host "2. Deploy using Bicep:"
Write-Host "   az deployment group create ``"
Write-Host "     --resource-group $ResourceGroupName ``"
Write-Host "     --template-file infra/main.bicep ``"
Write-Host "     --parameters containerImage=$ImageUri location=$Location"
Write-Host ""
Write-Host "3. Get the API URL:"
Write-Host "   `$url = az deployment group show ``"
Write-Host "     --resource-group $ResourceGroupName ``"
Write-Host "     --name main ``"
Write-Host "     --query properties.outputs.containerAppUrl.value -o tsv"
Write-Host ""
Write-Host "✓ Deployment preparation complete!" -ForegroundColor Green
