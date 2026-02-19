variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "app_name" {
  description = "Name of the application"
  type        = string
  default     = "genre-generator"
}

variable "repository_url" {
  description = "GitHub repository URL"
  type        = string
  default     = "https://github.com/vd-prasanth/GenreGenerator"
}

variable "access_token" {
  description = "GitHub personal access token with repo scope"
  type        = string
  sensitive   = true
}

variable "production_branch" {
  description = "Git branch to deploy"
  type        = string
  default     = "amplify-restructure"
}

variable "enable_auto_build" {
  description = "Enable automatic builds on git push"
  type        = bool
  default     = true
}

variable "openai_api_key" {
  description = "OpenAI API key for the backend Lambda function"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags for all resources"
  type        = map(string)
  default = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Project     = "GenreGenerator"
  }
}
