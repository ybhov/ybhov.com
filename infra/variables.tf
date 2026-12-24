variable "region" {
  description = "Region for the site bucket."
  type        = string
  default     = "us-east-2"
}

variable "domain_name" {
  description = "Domain to serve the site from. Must have a public Route 53 hosted zone in this account. Leave null to use only the CloudFront URL."
  type        = string
  default     = null
}

variable "github_repository" {
  description = "Repository allowed to deploy the site, as owner/name."
  type        = string
  default     = "ybhov/ybhov.com"
}

variable "create_github_oidc_provider" {
  description = "Set to false if this account already has the GitHub Actions OIDC provider; the existing one is used instead."
  type        = bool
  default     = true
}
