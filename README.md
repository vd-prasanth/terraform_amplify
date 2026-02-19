# AWS Amplify Terraform Deployment

Terraform configuration to deploy a web application using AWS Amplify with automatic CI/CD from Git.

## What This Creates

- **AWS Amplify App** connected to your Git repository
- **Automatic CI/CD Pipeline** - builds and deploys on every Git push
- **IAM Role** for Amplify service permissions
- **Branch Configuration** for your specified branch
- **Custom Domain** (optional)

## Prerequisites

1. **AWS Account** with credentials configured
2. **Terraform** installed (v1.0+)
3. **Git Repository** (GitHub, GitLab, Bitbucket, or CodeCommit)
4. **Personal Access Token** from your Git provider:
   - **GitHub**: Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token
     - Required scopes: `repo` (Full control of private repositories)
   - **GitLab**: Settings → Access Tokens → Add new token
     - Required scopes: `api`, `read_repository`
   - **Bitbucket**: Settings → App passwords → Create app password
     - Required permissions: `repository:read`, `repository:write`

## Setup Instructions

### Step 1: Configure Your Variables

```bash
# Copy the example file
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your actual values
# IMPORTANT: Never commit terraform.tfvars to Git!
```

**Required variables in `terraform.tfvars`:**
```hcl
repository_url = "https://github.com/YOUR-USERNAME/YOUR-REPO"
access_token   = "your_personal_access_token_here"
branch_name    = "main"
api_endpoint   = "https://your-backend-api-url.com/api"
```

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Review the Plan

```bash
terraform plan
```

### Step 4: Deploy

```bash
terraform apply
```

Type `yes` when prompted.

### Step 5: Get Your App URL

After successful deployment:
```bash
terraform output app_url
```

Your app will be available at: `https://main.xxxxx.amplifyapp.com`

## Environment Variables

The Amplify build will have access to:
- `VITE_API_ENDPOINT` - Your backend API endpoint (from `api_endpoint` variable)
- `NODE_ENV` - Set to "production"

Add more in `main.tf` under `environment_variables` if needed.

## Build Specification

Default build spec (for Vite/React/Vue apps):
```yaml
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
```

To customize, set `custom_build_spec` in `terraform.tfvars`.

## Continuous Deployment

Once deployed:
1. Push changes to your Git branch
2. Amplify automatically detects the push
3. Builds your application
4. Deploys to production
5. View build logs in AWS Console

## Custom Domain (Optional)

To use a custom domain:
1. Set `custom_domain = "yourdomain.com"` in `terraform.tfvars`
2. Run `terraform apply`
3. Update your domain's DNS with the provided CNAME records
4. Wait for SSL certificate validation (~15-30 minutes)

## Monitoring

- **AWS Console**: https://console.aws.amazon.com/amplify
- View build logs, deployment history, and rollback if needed
- Monitor build duration and costs

## Cost Estimation

- **Build time**: ~$0.01 per build minute
- **Hosting**: ~$0.15 per GB served
- **Free tier**: 1,000 build minutes/month, 15 GB served/month

## Cleanup

To destroy all resources:
```bash
terraform destroy
```

## Troubleshooting

**Build Fails:**
- Check build logs in AWS Amplify Console
- Verify `package.json` has correct build script
- Ensure all dependencies are in `package.json`

**Access Token Issues:**
- Regenerate token with correct scopes
- Update `terraform.tfvars` and run `terraform apply`

**App Not Loading:**
- Check browser console for CORS errors
- Verify `VITE_API_ENDPOINT` is correct
- Ensure API endpoint is accessible publicly

## Security Notes

- ✅ `terraform.tfvars` is in `.gitignore` - NEVER commit it
- ✅ Access token is marked sensitive in Terraform
- ✅ Rotate access tokens regularly
- ✅ Use least-privilege IAM policies in production

## Next Steps

After deployment:
1. Configure backend API endpoint
2. Set up custom domain (optional)
3. Configure environment-specific variables
4. Set up branch protection rules in Git
5. Configure build notifications (Slack/Email)
- **Dependencies**: Using `depends_on` for proper resource ordering
- **Outputs**: Displaying useful information after deployment
- **File Upload**: Using `aws_s3_object` to upload local files
- **Random Resources**: Creating unique bucket names

## Customization

- Change the AWS region in `provider` block
- Modify `index.html` for your content
- Adjust bucket name prefix in `aws_s3_bucket` resource
