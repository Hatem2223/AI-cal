from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import joblib
import numpy as np
import os

app = FastAPI(
    title="Calories Prediction API",
    description="XGBoost model to predict calories burnt based on exercise metrics",
    version="1.0.0"
)

# Load model at startup
MODEL_PATH = os.getenv("MODEL_PATH", "models/xgboost_model.pkl")

try:
    model = joblib.load(MODEL_PATH)
    print(f"Model loaded successfully from {MODEL_PATH}")
except Exception as e:
    print(f"Error loading model: {e}")
    model = None

class PredictionInput(BaseModel):
    gender: int  # 0: male, 1: female
    age: float
    height: float
    weight: float
    duration: float
    heart_rate: float
    body_temp: float

class PredictionOutput(BaseModel):
    calories_burnt: float
    confidence: str = "Model-based prediction"

@app.get("/")
def read_root():
    return {
        "message": "Calories Prediction API",
        "description": "Predict calories burnt using XGBoost model",
        "endpoints": {
            "health": "/health",
            "predict": "/predict",
            "docs": "/docs"
        }
    }

@app.get("/health")
def health_check():
    if model is None:
        return {"status": "unhealthy", "message": "Model not loaded"}
    return {"status": "healthy", "message": "API is running"}

@app.post("/predict", response_model=PredictionOutput)
def predict(input_data: PredictionInput):
    if model is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    
    try:
        # Prepare features in the correct order
        features = np.array([
            input_data.gender,
            input_data.age,
            input_data.height,
            input_data.weight,
            input_data.duration,
            input_data.heart_rate,
            input_data.body_temp
        ]).reshape(1, -1)
        
        # Make prediction
        prediction = model.predict(features)[0]
        
        return PredictionOutput(
            calories_burnt=float(prediction),
            confidence="Model-based prediction"
        )
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Prediction error: {str(e)}")

@app.post("/predict-batch")
def predict_batch(inputs: list[PredictionInput]):
    if model is None:
        raise HTTPException(status_code=503, detail="Model not loaded")
    
    try:
        features = np.array([
            [
                inp.gender,
                inp.age,
                inp.height,
                inp.weight,
                inp.duration,
                inp.heart_rate,
                inp.body_temp
            ]
            for inp in inputs
        ])
        
        predictions = model.predict(features)
        
        return {
            "predictions": [
                {"calories_burnt": float(pred)}
                for pred in predictions
            ]
        }
    except Exception as e:
        raise HTTPException(status_code=400, detail=f"Batch prediction error: {str(e)}")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
