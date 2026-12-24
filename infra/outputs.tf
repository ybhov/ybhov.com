output "site_url" {
  value = "https://${coalesce(var.domain_name, aws_cloudfront_distribution.site.domain_name)}"
}

output "github_actions_variables" {
  description = "Repository variables the deploy workflow needs."
  value = {
    AWS_REGION          = var.region
    AWS_DEPLOY_ROLE_ARN = aws_iam_role.deploy.arn
    S3_BUCKET           = aws_s3_bucket.site.id
    CLOUDFRONT_ID       = aws_cloudfront_distribution.site.id
  }
}
