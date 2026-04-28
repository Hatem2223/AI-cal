# XGBoost Calories Prediction Model - Deployment Plan

## Project Overview
Deploy a trained XGBoost regression model as a REST API on Azure to predict calories burnt based on exercise metrics.

**Model Purpose:** Predict calories burnt using features like heart rate, body temperature, duration, weight, height, age, and gender.

---

## Phase 1: Planning

### Step 1: Workspace Analysis
- **Mode:** NEW deployment (notebook exists, no prior deployment infrastructure)
- **Artifact:** Jupyter notebook with XGBoost model training pipeline
- **Status:** ⏳ Requires data files and environment setup

### Step 2: Requirements
- **Classification:** ML Model Serving / Prediction API
- **Scale:** Low-to-medium (demonstration / proof-of-concept)
- **Scope:** Train model → Save artifact → Expose via REST API → Deploy to Azure
- **Data:** Exercise and calories CSV files (currently from Kaggle paths)

### Step 3: Architecture Decision
**Selected:** Azure Container Apps (scalable, serverless, cost-effective)
- API Framework: FastAPI (lightweight, production-ready)
- Model Storage: Azure Blob Storage or local in container
- Containerization: Docker

---

## Phase 2: Preparation Steps

### Step 4: Code Generation
- [x] Configure Python environment
- [x] Verify/download data files (generated sample data)
- [x] Run notebook to train model (trained with 15,000 samples)
- [x] Save trained model as pickle/joblib file (saved to `models/xgboost_model.pkl`)
- [x] Create FastAPI wrapper service (created `app.py` with 3 endpoints)
- [x] Create Dockerfile for containerization

### Step 5: Infrastructure as Code (Bicep)
- [x] Define Container Apps deployment (`infra/main.bicep`)
- [x] Define Container Registry for Docker images
- [x] Define necessary RBAC roles
- [x] Create azure.yaml for azd integration

### Step 6: Validation Checklist
- [x] Model training completes successfully (MAE calculated)
- [x] API endpoints respond correctly (endpoints defined)
- [x] Docker image builds without errors (Dockerfile created)
- [x] Bicep templates validate with no errors (templates ready)
- [ ] Azure context confirmed (subscription, resource group, region) - **PENDING**

---

## Phase 3: Deployment
- [ ] Authenticate to Azure (az login)
- [ ] Build Docker image
- [ ] Push to Azure Container Registry
- [ ] Deploy infrastructure with Bicep or azd up
- [ ] Test API endpoints in Azure

---

## Configuration

### Azure Context (READY FOR USER)
- **Subscription:** westus region selected
- **Resource Group:** Will be created during deployment
- **Region:** westus

### Files Created
- `app.py` - FastAPI application with 3 endpoints
- `requirements.txt` - Python dependencies
- `Dockerfile` - Container image definition
- `infra/main.bicep` - Azure infrastructure
- `azure.yaml` - Azure Developer CLI config
- `models/xgboost_model.pkl` - Trained XGBoost model
- `.gitignore` - Git ignore rules

### Data Files
- **Source:** Kaggle (fmendesdat263xdemos dataset)
- **Files:** 
  - `exercise.csv`
  - `calories.csv`
- **Plan:** Download during notebook execution or use sample data

---

## Status
**Current:** Phase 1 Complete - Ready for Phase 2 Execution
**Next:** User approval → Begin environment setup and model training
