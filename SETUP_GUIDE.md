# 🚀 Quick Setup Guide - Option A (Production + Staging)

## Prerequisites Checklist

- [ ] AWS credentials configured (`aws configure`)
- [ ] Terraform installed
- [ ] Git repository created for your app
- [ ] Both `main` and `develop` branches exist in your repo
- [ ] GitHub Personal Access Token generated

---

## Step-by-Step Setup

### 1. Create Your Application Repository

**In your application repository folder:**

```bash
# Copy the Copilot prompt and create your app
# Use: COPILOT_PROMPT_FOR_APP_REPO.md

# After app is created, initialize Git
git init
git add .
git commit -m "Initial commit: Topic Generator app"

# Create remote repository on GitHub, then:
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO.git
git branch -M main
git push -u origin main

# Create develop branch
git checkout -b develop
git push -u origin develop
```

---

### 2. Get GitHub Personal Access Token

1. Go to: https://github.com/settings/tokens
2. Click "Generate new token (classic)"
3. Set expiration: 90 days (or longer)
4. Select scope: ✅ **repo** (Full control of private repositories)
5. Click "Generate token"
6. **Copy the token** (you won't see it again!)

---

### 3. Configure Terraform Variables

**Edit `terraform.tfvars` in this repository:**

```bash
# Open in VS Code
code terraform.tfvars
```

**Update these values:**
```hcl
repository_url = "https://github.com/YOUR-USERNAME/YOUR-REPO"
access_token   = "ghp_xxxxxxxxxxxxxxxxxxxxx"  # Your token
api_endpoint   = "https://your-backend-api-url.com/api"
```

---

### 4. Deploy Infrastructure

```powershell
# Initialize Terraform
terraform init

# Preview what will be created
terraform plan

# Create the infrastructure
terraform apply
```

Type `yes` when prompted.

---

### 5. Get Your URLs

```powershell
# View all outputs
terraform output

# Get specific URLs
terraform output production_url
terraform output staging_url
```

**You'll get:**
- **Staging**: `https://develop.xxxxx.amplifyapp.com`
- **Production**: `https://main.xxxxx.amplifyapp.com`

---

## Daily Workflow

### Working on a New Feature

```bash
# Start from develop
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/improve-search

# Make your changes
# ... edit code ...

# Commit and push
git add .
git commit -m "Improve search functionality"
git push origin feature/improve-search
```

---

### Deploy to Staging

```bash
# Merge to develop
git checkout develop
git merge feature/improve-search
git push origin develop
```

**⏱️ Wait ~2-5 minutes**, then visit:
```
https://develop.xxxxx.amplifyapp.com
```

Check AWS Console for build logs:
```
https://console.aws.amazon.com/amplify
```

---

### Deploy to Production

**After testing on staging:**

```bash
# Merge to main
git checkout main
git pull origin main
git merge develop
git push origin main
```

**⏱️ Wait ~2-5 minutes**, then visit:
```
https://main.xxxxx.amplifyapp.com
```

---

## Monitoring & Troubleshooting

### View Build Logs

1. Go to: https://console.aws.amazon.com/amplify
2. Click your app: "topic-generator-app"
3. Click branch (main or develop)
4. View build details and logs

### Common Issues

**Build Fails:**
- Check `package.json` has `build` script
- Verify all dependencies are listed
- Check build logs for specific errors

**API Not Working:**
- Verify `VITE_API_ENDPOINT` in build environment variables
- Check browser console for CORS errors
- Ensure backend API is accessible

**Branch Not Deploying:**
- Ensure branch exists in Git repo
- Check if auto-build is enabled
- Manually trigger build in AWS Console

---

## Quick Commands Reference

```bash
# Check current branch
git branch

# Switch branches
git checkout main
git checkout develop

# See deployment status
terraform output

# Update infrastructure
terraform apply

# Destroy everything
terraform destroy
```

---

## Next Steps

1. ✅ Complete setup above
2. ✅ Test staging deployment
3. ✅ Test production deployment
4. 🔧 Configure custom domain (optional)
5. 🔧 Set up monitoring/alerts
6. 🔧 Configure branch protection rules on GitHub

---

## Need Help?

- **Terraform errors**: Check `terraform plan` output
- **Build errors**: Check AWS Amplify Console logs
- **Git issues**: See `GIT_WORKFLOW_GUIDE.md`
- **App issues**: Check browser console

**Everything is configured for Option A (Production + Staging)!** 🎉
