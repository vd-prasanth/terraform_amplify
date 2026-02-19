# Provider configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# =============================================================================
# LAMBDA BACKEND
# =============================================================================

# IAM Role for Lambda
resource "aws_iam_role" "lambda" {
  name = "${var.app_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Build Lambda deployment package from the repo's api/ folder
resource "null_resource" "lambda_build" {
  triggers = {
    build_trigger = sha256(join(",", [var.repository_url, var.production_branch, "v3"]))
  }

  provisioner "local-exec" {
    command     = <<-EOT
      $ErrorActionPreference = 'Stop'
      if (Test-Path 'lambda_build') { Remove-Item -Recurse -Force 'lambda_build' }
      if (Test-Path 'lambda_package.zip') { Remove-Item -Force 'lambda_package.zip' }
      git clone --branch ${var.production_branch} --single-branch --depth 1 ${var.repository_url} lambda_build
      pip install -r lambda_build/api/requirements.txt mangum --platform manylinux2014_x86_64 --only-binary=:all: --implementation cp --python-version 3.12 -t lambda_build/api/ --quiet --no-cache-dir
      Compress-Archive -Path 'lambda_build/api/*' -DestinationPath 'lambda_package.zip' -Force
      Remove-Item -Recurse -Force 'lambda_build'
    EOT
    interpreter = ["PowerShell", "-Command"]
  }
}

# Lambda Function
resource "aws_lambda_function" "backend" {
  function_name = "${var.app_name}-backend"
  role          = aws_iam_role.lambda.arn
  handler       = "main.handler"
  runtime       = "python3.12"
  timeout       = 30
  memory_size   = 256

  filename         = "${path.module}/lambda_package.zip"
  source_code_hash = base64sha256(null_resource.lambda_build.id)

  environment {
    variables = {
      OPENAI_API_KEY = var.openai_api_key
    }
  }

  depends_on = [null_resource.lambda_build]

  tags = var.tags
}

# Lambda Function URL (direct HTTPS endpoint — no API Gateway needed)
resource "aws_lambda_function_url" "backend" {
  function_name      = aws_lambda_function.backend.function_name
  authorization_type = "NONE"

  cors {
    allow_origins = ["*"]
    allow_methods = ["*"]
    allow_headers = ["content-type"]
    max_age       = 86400
  }
}

# Allow public access to Lambda Function URL
resource "aws_lambda_permission" "function_url_public" {
  statement_id           = "AllowPublicAccess"
  action                 = "lambda:InvokeFunctionUrl"
  function_name          = aws_lambda_function.backend.function_name
  principal              = "*"
  function_url_auth_type = "NONE"
}

# =============================================================================
# AMPLIFY FRONTEND (Static Site)
# =============================================================================

# IAM Role for Amplify
resource "aws_iam_role" "amplify" {
  name = "${var.app_name}-amplify-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "amplify.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "amplify" {
  role       = aws_iam_role.amplify.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess-Amplify"
}

# Amplify App — Static frontend
resource "aws_amplify_app" "frontend" {
  name       = var.app_name
  repository = var.repository_url

  access_token         = var.access_token
  iam_service_role_arn = aws_iam_role.amplify.arn

  platform = "WEB"

  build_spec = <<-EOT
version: 1
frontend:
  phases:
    build:
      commands:
        - echo "window.ENV={API_ENDPOINT:\"$API_ENDPOINT\"};" > env-config.js
        - grep -q env-config.js index.html || sed -i "s|</head>|<script src=\"env-config.js\"></script></head>|" index.html
  artifacts:
    baseDirectory: /
    files:
      - index.html
      - app.js
      - style.css
      - env-config.js
EOT

  environment_variables = {
    API_ENDPOINT = trimsuffix(aws_lambda_function_url.backend.function_url, "/")
  }

  enable_branch_auto_build    = var.enable_auto_build
  enable_branch_auto_deletion = false

  custom_rule {
    source = "/<*>"
    status = "404-200"
    target = "/index.html"
  }

  tags = var.tags
}

# Amplify Branch
resource "aws_amplify_branch" "production" {
  app_id      = aws_amplify_app.frontend.id
  branch_name = var.production_branch
  stage       = "PRODUCTION"

  enable_auto_build = var.enable_auto_build

  tags = var.tags
}


