# Deploy XGBoost Calories Prediction to Netlify

Netlify is the easiest way to deploy this project! Here's how:

## Prerequisites
- GitHub account (free)
- Netlify account (free)
- Your project pushed to GitHub

## Step 1: Push Project to GitHub

### Create new repository
```bash
cd c:\Users\HUAWEI\Downloads\XGB
git init
git add .
git commit -m "Initial commit: XGBoost Calories Prediction API"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/xgboost-calories.git
git push -u origin main
```

## Step 2: Deploy to Netlify

### Option A: Netlify Web UI (Easiest)

1. Go to **https://app.netlify.com**
2. Click **"New site from Git"**
3. Choose **GitHub**
4. Select your repository `xgboost-calories`
5. Configure build settings:
   - **Build command**: `pip install -r requirements.txt`
   - **Publish directory**: `netlify`
   - **Functions directory**: `netlify/functions`
   - **Python runtime**: 3.11
6. Click **"Deploy site"**
7. Done! Your site is live 🎉

### Option B: Netlify CLI

```powershell
# Install Netlify CLI
npm install -g netlify-cli

# Login to Netlify
netlify login

# Navigate to project
cd c:\Users\HUAWEI\Downloads\XGB

# Deploy
netlify deploy --prod

# Or with build
netlify build
netlify deploy
```

## Step 3: Test Your Deployment

Once deployed, Netlify will give you a URL like: `https://your-site-name.netlify.app`

### Test endpoints:

1. **Home page**: `https://your-site-name.netlify.app`
   - You'll see the interactive prediction UI

2. **API function**: `https://your-site-name.netlify.app/.netlify/functions/predict`
   - Try this test:
   ```bash
   curl -X POST https://your-site-name.netlify.app/.netlify/functions/predict \
     -H "Content-Type: application/json" \
     -d '{
       "gender": 0,
       "age": 35,
       "height": 175,
       "weight": 75,
       "duration": 20,
       "heart_rate": 120,
       "body_temp": 38.5
     }'
   ```

## Features

✅ **Frontend UI** - Beautiful, responsive interface in `netlify/index.html`
✅ **Serverless Backend** - Python function in `netlify/functions/predict.py`
✅ **XGBoost Model** - Trained model included in `models/`
✅ **Automatic Deployment** - Redeploy on every GitHub push
✅ **SSL/HTTPS** - Included for free
✅ **Analytics** - Built-in monitoring

## Project Structure

```
netlify/
├── index.html          # Web UI
└── functions/
    └── predict.py      # Serverless function

netlify.toml           # Netlify configuration
models/
└── xgboost_model.pkl  # Trained model
```

## Environment Variables (Optional)

If you need environment variables, add them in Netlify UI:
- **Site settings** → **Build & deploy** → **Environment**

## Pricing

- **Free tier**: 
  - 300 total build minutes/month
  - Unlimited serverless function invocations
  - 1 concurrent build
  
- **Pro**: $19/month
  - 3000 build minutes/month
  - Better build concurrency

> For this project, the free tier is more than sufficient!

## Troubleshooting

### Build fails with "Model not found"

**Solution**: Ensure `models/xgboost_model.pkl` is in your Git repository:
```bash
git add models/xgboost_model.pkl
git commit -m "Add trained model"
git push
```

### Function timeout

**Solution**: The Python model loading can take time. Netlify has a 30-second timeout which should be sufficient. If it exceeds:
- Upgrade to Netlify Pro
- Consider pre-loading the model at build time

### CORS errors

**Solution**: Already handled in the function, but if you get CORS errors:
- Check browser console for full error message
- Ensure requests use `/.netlify/functions/predict` path

### Model predictions are wrong

**Solution**: The model expects features in this exact order:
1. Gender (0=male, 1=female)
2. Age (years)
3. Height (cm)
4. Weight (kg)
5. Duration (minutes)
6. Heart Rate (bpm)
7. Body Temperature (°C)

## Monitoring

After deployment, monitor your site:
- **Netlify Dashboard** → Your site → **Monitoring**
- See build logs, function logs, and bandwidth usage
- Set up alerts for failed deployments

## Redeploy

To redeploy after making changes:
```bash
git add .
git commit -m "Update message"
git push origin main
```

Netlify will automatically rebuild and deploy!

## Going Live

To connect a custom domain:
1. **Netlify Dashboard** → Your site → **Domain settings**
2. Add your domain
3. Update DNS records (Netlify provides instructions)

## Need Help?

- Netlify Docs: https://docs.netlify.com/
- Python Functions: https://docs.netlify.com/functions/overview/
- XGBoost Model: See `../DEPLOYMENT.md`

---

## Quick Commands Cheatsheet

```powershell
# Test locally
uvicorn app:app --reload

# Build frontend
cd netlify

# Deploy with CLI
netlify deploy --prod

# View logs
netlify logs
```

**Your app is now deployed! 🚀**
