# XGBoost Calories Prediction API - Deployment Guide

## Prerequisites

### 1. Install Azure CLI
Visit: https://learn.microsoft.com/en-us/cli/azure/install-azure-cli

For Windows, download the MSI installer from: https://aka.ms/installazurecliwindows

### 2. Install Docker Desktop
Download from: https://www.docker.com/products/docker-desktop

### 3. Verify Installations
```powershell
az --version
docker --version
```

## Deployment Steps

### Step 1: Login to Azure
```powershell
az login
```
This will open your browser to authenticate.

### Step 2: Verify Azure Subscription
```powershell
az account show
az account list -o table
```

### Step 3: Set Default Subscription (if needed)
```powershell
az account set --subscription "<subscription-id>"
```

### Step 4: Create Resource Group
```powershell
$resourceGroupName = "xgboost-calories-pred-rg"
$location = "westus"

az group create --name $resourceGroupName --location $location
```

### Step 5: Build Docker Image Locally (Optional - for testing)
```powershell
cd c:\Users\HUAWEI\Downloads\XGB
docker build -t calories-prediction:latest .
docker run -p 8000:8000 calories-prediction:latest
```

Test the API:
- Health: http://localhost:8000/health
- Docs: http://localhost:8000/docs
- Prediction: POST http://localhost:8000/predict

### Step 6: Create Azure Container Registry
```powershell
$registryName = "caloriesprednw$(Get-Random -Minimum 1000 -Maximum 9999)"
$location = "westus"

az acr create --resource-group $resourceGroupName `
  --name $registryName --sku Basic
```

### Step 7: Push Docker Image to ACR
```powershell
# Get ACR login server
$loginServer = az acr show --name $registryName --query loginServer --output tsv

# Login to ACR
az acr login --name $registryName

# Build and push
docker build -t $loginServer/calories-api:latest .
docker push $loginServer/calories-api:latest
```

### Step 8: Deploy Using Bicep
```powershell
# Get the full image URI
$imageUri = "$loginServer/calories-api:latest"

# Deploy Bicep template
az deployment group create `
  --resource-group $resourceGroupName `
  --template-file infra/main.bicep `
  --parameters containerImage=$imageUri location=$location

# Get the Container App URL
$containerAppUrl = az deployment group show `
  --resource-group $resourceGroupName `
  --name main `
  --query properties.outputs.containerAppUrl.value --output tsv

Write-Host "API URL: $containerAppUrl"
```

### Step 9: Test the Deployed API
```powershell
# Health check
Invoke-WebRequest -Uri "$containerAppUrl/health"

# Prediction request (replace URL)
$prediction = @{
    gender = 0
    age = 35
    height = 175
    weight = 75
    duration = 20
    heart_rate = 120
    body_temp = 38.5
}

Invoke-WebRequest -Uri "$containerAppUrl/predict" `
  -Method POST `
  -ContentType "application/json" `
  -Body ($prediction | ConvertTo-Json)
```

## API Endpoints

### 1. Health Check
- **URL**: `GET /health`
- **Response**: `{"status": "healthy"}`

### 2. Single Prediction
- **URL**: `POST /predict`
- **Body**:
```json
{
  "gender": 0,        // 0: male, 1: female
  "age": 35,
  "height": 175,      // cm
  "weight": 75,       // kg
  "duration": 20,     // minutes
  "heart_rate": 120,  // bpm
  "body_temp": 38.5   // °C
}
```
- **Response**:
```json
{
  "calories_burnt": 245.5,
  "confidence": "Model-based prediction"
}
```

### 3. Batch Prediction
- **URL**: `POST /predict-batch`
- **Body**: Array of prediction inputs
- **Response**: Array of predictions

### 4. API Documentation
- **URL**: `GET /docs` - Interactive Swagger UI
- **URL**: `GET /redoc` - ReDoc documentation

## Cleanup

To remove all resources:
```powershell
az group delete --name $resourceGroupName --yes
```

## Troubleshooting

### Container won't start
```powershell
# Check container logs
az containerapp logs show --name calories-pred-app --resource-group $resourceGroupName
```

### Image push failed
```powershell
# Verify ACR credentials
az acr credential show --name $registryName
```

### Deployment failed
```powershell
# Check deployment errors
az deployment group list --resource-group $resourceGroupName
```

## Alternative: Using Azure Developer CLI (azd)

If you have Azure Developer CLI installed:

```powershell
cd c:\Users\HUAWEI\Downloads\XGB
azd up
```

This single command will:
- Build the Docker image
- Create/update Azure resources
- Deploy the container
- Display the API endpoint URL

## Cost Estimation

- **Container Apps**: ~$40-60/month (varies by usage)
- **Container Registry**: ~$5/month
- **Log Analytics**: ~$0.30-2/month (data ingestion)

Total: Approximately $50-70/month for production-ready deployment

---

For questions, visit Azure documentation:
- Container Apps: https://learn.microsoft.com/azure/container-apps/
- Bicep: https://learn.microsoft.com/azure/azure-resource-manager/bicep/
