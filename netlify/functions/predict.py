import json
import os
import sys
import joblib
import numpy as np

# Load model (will be cached after first load)
MODEL_PATH = os.path.join(os.path.dirname(__file__), '..', '..', 'models', 'xgboost_model.pkl')
try:
    model = joblib.load(MODEL_PATH)
except Exception as e:
    print(f"Warning: Could not load model from {MODEL_PATH}: {e}", file=sys.stderr)
    # Try alternative path for Netlify
    try:
        model = joblib.load('/opt/build/repo/models/xgboost_model.pkl')
    except:
        model = None

def handler(event, context):
    """
    Netlify Function to predict calories burnt
    """
    # Handle CORS
    headers = {
        'Content-Type': 'application/json',
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Headers': 'Content-Type',
        'Access-Control-Allow-Methods': 'POST, OPTIONS'
    }

    # Handle preflight
    if event['httpMethod'] == 'OPTIONS':
        return {
            'statusCode': 200,
            'headers': headers,
            'body': ''
        }

    if event['httpMethod'] != 'POST':
        return {
            'statusCode': 405,
            'headers': headers,
            'body': json.dumps({'error': 'Method not allowed'})
        }

    if model is None:
        return {
            'statusCode': 503,
            'headers': headers,
            'body': json.dumps({'error': 'Model not loaded'})
        }

    try:
        body = json.loads(event['body'])

        # Validate input
        required_fields = ['gender', 'age', 'height', 'weight', 'duration', 'heart_rate', 'body_temp']
        for field in required_fields:
            if field not in body:
                return {
                    'statusCode': 400,
                    'headers': headers,
                    'body': json.dumps({'error': f'Missing field: {field}'})
                }

        # Prepare features
        features = np.array([
            float(body['gender']),
            float(body['age']),
            float(body['height']),
            float(body['weight']),
            float(body['duration']),
            float(body['heart_rate']),
            float(body['body_temp'])
        ]).reshape(1, -1)

        # Make prediction
        prediction = model.predict(features)[0]

        return {
            'statusCode': 200,
            'headers': headers,
            'body': json.dumps({
                'calories_burnt': float(prediction),
                'confidence': 'Model-based prediction'
            })
        }

    except json.JSONDecodeError:
        return {
            'statusCode': 400,
            'headers': headers,
            'body': json.dumps({'error': 'Invalid JSON'})
        }
    except Exception as e:
        print(f"Error: {str(e)}", file=sys.stderr)
        return {
            'statusCode': 500,
            'headers': headers,
            'body': json.dumps({'error': f'Prediction error: {str(e)}'})
        }
