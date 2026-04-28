import pandas as pd
import numpy as np

# Create sample exercise data
np.random.seed(42)
n_samples = 15000

exercise_data = pd.DataFrame({
    'User_ID': range(1, n_samples + 1),
    'Gender': np.random.choice(['male', 'female'], n_samples),
    'Age': np.random.uniform(20, 65, n_samples).astype(int),
    'Height': np.random.normal(174, 10, n_samples),
    'Weight': np.random.normal(74, 15, n_samples),
    'Duration': np.random.uniform(5, 30, n_samples),
    'Heart_Rate': np.random.normal(95, 20, n_samples),
    'Body_Temp': np.random.normal(40, 2, n_samples)
})

# Create calories data
calories_data = pd.DataFrame({
    'Calories': 50 + 0.5 * exercise_data['Duration'] + 0.1 * exercise_data['Heart_Rate'] + 5 * exercise_data['Body_Temp'] + np.random.normal(0, 10, n_samples)
})

# Save to CSV files in the data directory
exercise_data.to_csv('data/exercise.csv', index=False)
calories_data.to_csv('data/calories.csv', index=False)
print("Sample data created successfully!")
print(f"Exercise data shape: {exercise_data.shape}")
print(f"Calories data shape: {calories_data.shape}")
