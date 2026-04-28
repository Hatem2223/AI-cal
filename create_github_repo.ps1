param(
    [string]$RepoName = "AI-cal",
    [string]$Visibility = "public"
)

# Usage: set GITHUB_TOKEN env var, then run this script
# $env:GITHUB_TOKEN = 'ghp_...'
# .\create_github_repo.ps1 -RepoName "AI-cal"

if (-not $env:GITHUB_TOKEN) {
    Write-Host "ERROR: Please set environment variable GITHUB_TOKEN with a personal access token (repo scope)" -ForegroundColor Red
    exit 1
}

$token = $env:GITHUB_TOKEN
$headers = @{ Authorization = "token $token"; Accept = 'application/vnd.github+json'; 'User-Agent' = 'AI-cal-deployer' }
$body = @{ name = $RepoName; private = ($Visibility -ne 'public') } | ConvertTo-Json

Write-Host "Creating GitHub repository '$RepoName'..."

$response = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method Post -Headers $headers -Body $body -ErrorAction Stop

if ($response -and $response.clone_url) {
    Write-Host "Repository created: $($response.html_url)" -ForegroundColor Green
    $branch = (git branch --show-current).Trim()
    if (-not $branch) { $branch = "main" }
    Write-Host "Setting remote origin and pushing branch '$branch'..."

    git remote remove origin 2>$null | Out-Null
    git remote add origin $response.clone_url
    git push -u origin $branch

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Pushed to GitHub successfully." -ForegroundColor Green
        Write-Host "Repo URL: $($response.html_url)"
    } else {
        Write-Host "Failed to push. Please push manually:" -ForegroundColor Yellow
        Write-Host "  git remote add origin $($response.clone_url)"
        Write-Host "  git push -u origin $branch"
    }
} else {
    Write-Host "Repository creation failed. Response: $response" -ForegroundColor Red
}
