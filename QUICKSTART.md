# Quick Start - Test API Locally First

Before deploying to Azure, test the API locally:

## 1. Install runtime dependencies
```powershell
cd c:\Users\HUAWEI\Downloads\XGB
pip install -r requirements.txt
```

## 2. Start the API server
```powershell
uvicorn app:app --host 0.0.0.0 --port 8000 --reload
```

## 3. Test the API

### Health check
```powershell
Invoke-WebRequest -Uri http://localhost:8000/health
```

### Interactive docs
Open browser: http://localhost:8000/docs

### Single prediction
```powershell
$body = @{
    gender = 0
    age = 35
    height = 175.0
    weight = 75.0
    duration = 20.0
    heart_rate = 120.0
    body_temp = 38.5
} | ConvertTo-Json

Invoke-WebRequest -Uri http://localhost:8000/predict `
  -Method POST `
  -ContentType "application/json" `
  -Body $body
```

Expected response:
```json
{
  "calories_burnt": 250.5,
  "confidence": "Model-based prediction"
}
```

---

# Once Ready for Azure Deployment

After testing locally, use one of these options:

## Option A: Azure CLI (Recommended)
Once `az` CLI is available:
```powershell
az login
.\deploy.ps1
```

## Option B: Azure Portal (Manual)
1. Go to https://portal.azure.com
2. Create a Container Registry
3. Create a Container App
4. Deploy your Docker image

## Option C: Docker + Manual Steps
```powershell
# Build image
docker build -t calories-api:latest .

# Run locally first
docker run -p 8000:8000 calories-api:latest

# Then push to registry manually
```

---

## Monitoring the Deployment

Once deployed to Azure Container Apps:
- **API URL**: Check Container App → Settings → Ingress
- **Logs**: Container App → Monitoring → Log Stream
- **Metrics**: Container App → Metrics → CPU, Memory, Requests

---

## Cost Estimate (Production)
- Container Apps: $40-60/month
- Container Registry: $5/month
- Logging: $0.50-2/month
- **Total**: ~$50-70/month

For development/testing, consider using:
- Azure Container Instances (pay-per-second)
- App Service Free tier (limited)
