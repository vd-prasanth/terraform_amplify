# Advanced Features Configuration Guide

This guide explains how to configure the three advanced features for your AWS Amplify deployment.

---

## 1️⃣ Custom Domain Configuration

### What It Does
- Provides a friendly, branded URL (e.g., `myapp.com` instead of `xxxxx.amplifyapp.com`)
- Automatic HTTPS/SSL certificate provisioning
- Supports www subdomain and staging subdomain

### Setup Steps

#### Step 1: Configure in terraform.tfvars
```hcl
custom_domain = "myapp.com"  # Your domain
enable_www_subdomain = true  # Enable www.myapp.com
```

#### Step 2: Deploy
```powershell
terraform apply
```

#### Step 3: Get DNS Records
```powershell
terraform output custom_domain_status
```

This returns DNS records like:
```
CNAME: _abc123.myapp.com
Value: _xyz789.acm-validations.aws
```

#### Step 4: Update Your DNS
Go to your domain registrar (GoDaddy, Namecheap, Route53, etc.) and add:

**For domain verification:**
- Type: `CNAME`
- Name: `_abc123` (from output above)
- Value: `_xyz789.acm-validations.aws`

**For the app:**
- Type: `CNAME`
- Name: `@` (or leave blank for root domain)
- Value: From Amplify Console

**For www subdomain:**
- Type: `CNAME`
- Name: `www`
- Value: From Amplify Console

#### Step 5: Wait for Verification
- SSL certificate: ~15-30 minutes
- DNS propagation: Up to 48 hours

### Result
- `https://myapp.com` → Production (main branch)
- `https://www.myapp.com` → Production (if enabled)
- `https://staging.myapp.com` → Staging (if enabled)

---

## 2️⃣ WAF Firewall Protection

### What It Does
- Protects against common web attacks (SQL injection, XSS, etc.)
- Rate limiting to prevent DDoS attacks
- Blocks known malicious IPs and bots
- AWS Managed Rules automatically updated

### Setup Steps

#### Step 1: Enable in terraform.tfvars
```hcl
enable_waf = true
waf_acl_arn = ""  # Leave empty to create new WAF
```

#### Step 2: Deploy
```powershell
terraform apply
```

This creates a WAF Web ACL with:
- ✅ AWS Managed Core Rule Set (OWASP Top 10)
- ✅ Known Bad Inputs protection
- ✅ Rate limiting (1000 requests per 5 min per IP)

#### Step 3: Verify
```powershell
terraform output waf_acl_arn
```

### Customization

To use an existing WAF:
```hcl
enable_waf = true
waf_acl_arn = "arn:aws:wafv2:us-east-1:123456789012:global/webacl/my-waf/abc-123"
```

### Monitoring

View WAF metrics in AWS Console:
```
CloudWatch → Metrics → WAF → WebACL
```

### Cost
- ~$5/month base fee
- ~$1 per million requests
- Free tier: Not included

---

## 3️⃣ Connect Additional Branches

### What It Does
- Deploy multiple branches simultaneously
- Separate URLs for feature branches, beta testing, etc.
- Each branch auto-deploys on push

### Setup Steps

#### Step 1: Configure in terraform.tfvars
```hcl
additional_branches = [
  {
    branch_name = "beta"
    stage       = "BETA"
  },
  {
    branch_name = "feature-new-ui"
    stage       = "DEVELOPMENT"
  }
]
```

#### Available Stages:
- `PRODUCTION` - Production environment
- `BETA` - Beta testing
- `DEVELOPMENT` - Development/testing
- `EXPERIMENTAL` - Experimental features
- `PULL_REQUEST` - For PR previews

#### Step 2: Create Branches in Git
```bash
cd /path/to/GenreGenerator

# Create beta branch
git checkout -b beta
git push -u origin beta

# Create feature branch
git checkout -b feature-new-ui
git push -u origin feature-new-ui
```

#### Step 3: Deploy
```powershell
terraform apply
```

#### Step 4: Get URLs
```powershell
terraform output
```

### Result
- `https://main.xxxxx.amplifyapp.com` → Production
- `https://beta.xxxxx.amplifyapp.com` → Beta branch
- `https://feature-new-ui.xxxxx.amplifyapp.com` → Feature branch

### Use Cases
- **Beta branch**: Pre-release testing
- **Feature branches**: Review before merge
- **Staging**: QA environment
- **Demo branches**: Client demos

---

## Complete Example Configuration

```hcl
# terraform.tfvars

# Custom Domain
custom_domain = "genregenerator.com"
enable_www_subdomain = true

# WAF Protection
enable_waf = true
waf_acl_arn = ""

# Additional Branches
additional_branches = [
  {
    branch_name = "develop"
    stage       = "DEVELOPMENT"
  },
  {
    branch_name = "beta"
    stage       = "BETA"
  }
]
```

After applying:
- ✅ `https://genregenerator.com` → Production
- ✅ `https://www.genregenerator.com` → Production
- ✅ `https://staging.genregenerator.com` → Develop
- ✅ `https://beta.xxxxx.amplifyapp.com` → Beta
- ✅ WAF protection active on all URLs

---

## Cost Breakdown

### Custom Domain
- **Free** (SSL certificate included)
- DNS hosting: Varies by provider

### WAF Firewall
- **$5/month** base fee
- **$1 per million** requests
- Managed rules: Included

### Additional Branches
- **Free** (same pricing as main branch)
- Pay for: Build minutes, bandwidth, storage

### Example Monthly Cost
- 3 branches × 100 build minutes = $3
- 10GB bandwidth = $1.50
- WAF protection = $5
- **Total: ~$10/month**

---

## Quick Commands

```powershell
# Apply changes
terraform apply

# View all URLs
terraform output

# View specific output
terraform output production_url
terraform output waf_acl_arn
terraform output additional_branches

# Disable a feature
# Set enable_waf = false in terraform.tfvars
terraform apply

# Remove additional branches
# Set additional_branches = [] in terraform.tfvars
terraform apply
```

---

## Troubleshooting

### Custom Domain Not Working
- Check DNS propagation: `nslookup myapp.com`
- Verify SSL certificate in Amplify Console
- Wait 48 hours for DNS changes

### WAF Blocking Legitimate Traffic
- Review WAF logs in CloudWatch
- Adjust rate limit in `main.tf`
- Add IP allowlist if needed

### Branch Not Deploying
- Ensure branch exists in Git: `git ls-remote`
- Check build logs in Amplify Console
- Verify `enable_auto_build = true`

---

**All three features are now configured and ready to use!** 🎉
