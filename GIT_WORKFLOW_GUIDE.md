# Git Workflow Guide for AWS Amplify Deployment

## Recommended Workflow for Your Topic Generator App

### Branch Structure
```
main (production)     ← Live website users see
  ↑
develop (staging)     ← Test before production
  ↑
feature/* branches    ← Your work-in-progress
```

---

## Initial Setup in Your Application Repository

### 1. Create Repository and Initial Commit
```bash
# Initialize Git (if not already done)
git init
git add .
git commit -m "Initial commit: Topic Generator app"

# Add remote (replace with your repo URL)
git remote add origin https://github.com/YOUR-USERNAME/topic-generator.git

# Push to main
git branch -M main
git push -u origin main
```

### 2. Create Develop Branch
```bash
# Create and push develop branch
git checkout -b develop
git push -u origin develop

# Set develop as default branch for development
git checkout develop
```

---

## Daily Development Workflow

### Starting a New Feature
```bash
# Make sure you're on develop
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/improve-ui
```

### Working on Your Feature
```bash
# Make changes to your code
# ... edit files ...

# Stage and commit
git add .
git commit -m "Improve UI with better styling"

# Push to remote (good for backup)
git push origin feature/improve-ui
```

### Testing on Staging
```bash
# Merge feature into develop
git checkout develop
git merge feature/improve-ui
git push origin develop

# ← Amplify auto-deploys to staging
# Wait ~2-5 minutes, then visit:
# https://develop.xxxxx.amplifyapp.com
```

### Deploying to Production
```bash
# If staging looks good, merge to main
git checkout main
git pull origin main
git merge develop
git push origin main

# ← Amplify auto-deploys to production
# Wait ~2-5 minutes, then visit:
# https://main.xxxxx.amplifyapp.com
```

### Clean Up Feature Branch
```bash
# Delete local branch
git branch -d feature/improve-ui

# Delete remote branch
git push origin --delete feature/improve-ui
```

---

## Quick Reference Commands

### Check Current Branch
```bash
git branch
```

### Switch Branches
```bash
git checkout main      # Production
git checkout develop   # Staging
```

### See What Changed
```bash
git status
git log --oneline
```

### Undo Last Commit (if not pushed)
```bash
git reset --soft HEAD~1
```

---

## GitHub Branch Protection (Recommended)

### Protect Main Branch
1. Go to GitHub repo → Settings → Branches
2. Add rule for `main` branch:
   - ✅ Require pull request reviews before merging
   - ✅ Require status checks to pass before merging
   - ✅ Do not allow bypassing the above settings

### Protect Develop Branch (Optional)
Same as above for `develop` branch

---

## Emergency Rollback

### If Production is Broken
```bash
# Option 1: Revert last commit
git checkout main
git revert HEAD
git push origin main

# Option 2: Use AWS Amplify Console
# Go to AWS Console → Amplify → Your App → Deployments
# Click "Redeploy" on previous successful build
```

---

## One-Time Setup After Creating Repo

### 1. In Your Application Repository
```bash
git checkout -b develop
git push -u origin develop
```

### 2. In This Terraform Repository
Edit `terraform.tfvars`:
```hcl
repository_url    = "https://github.com/YOUR-USERNAME/topic-generator"
production_branch = "main"
staging_branch    = "develop"
enable_staging    = true
```

### 3. Deploy Infrastructure
```bash
terraform init
terraform apply
```

### 4. Verify Both Environments
```bash
terraform output production_url  # Production URL
terraform output staging_url     # Staging URL
```

---

## Simplified Workflow (If You Want Single Branch)

### Disable Staging
In `terraform.tfvars`:
```hcl
enable_staging = false
```

### Simple Workflow
```bash
# Work directly on main (or create feature branches)
git checkout main
# ... make changes ...
git add .
git commit -m "Update feature"
git push origin main  # ← Deploys immediately
```

**Use this only for:** Personal projects, prototypes, low-risk apps

---

## Summary

**For Production Apps (Recommended):**
- Use `develop` → `main` workflow
- Test on staging before production
- Enable staging in Terraform

**For Simple Projects:**
- Disable staging
- Push directly to `main`
- Accept the risk of breaking production

Choose based on your needs!
