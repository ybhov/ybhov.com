# Runs against a mocked AWS provider, so no credentials are needed: `tofu test`.

# Set here so the tests don't depend on the live values in terraform.tfvars.
variables {
  domain_name                 = null
  create_github_oidc_provider = true
}

mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{}" }
  }
  mock_resource "aws_s3_bucket" {
    defaults = { arn = "arn:aws:s3:::ybhov-site-test" }
  }
  mock_resource "aws_cloudfront_distribution" {
    defaults = {
      arn         = "arn:aws:cloudfront::123456789012:distribution/TEST"
      domain_name = "test.cloudfront.net"
    }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::123456789012:role/test" }
  }
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::123456789012:oidc-provider/test" }
  }
}

mock_provider "aws" {
  alias = "us_east_1"

  mock_resource "aws_acm_certificate" {
    defaults = {
      arn = "arn:aws:acm:us-east-1:123456789012:certificate/test"
      domain_validation_options = [{
        domain_name           = "ybhov.com"
        resource_record_name  = "_test.ybhov.com"
        resource_record_type  = "CNAME"
        resource_record_value = "_test.acm-validations.aws"
      }]
    }
  }
}

run "without_domain" {
  assert {
    condition     = output.site_url == "https://test.cloudfront.net"
    error_message = "Should serve from the CloudFront URL when no domain is set."
  }

  assert {
    condition     = length(aws_route53_record.site) == 0 && length(aws_acm_certificate.site) == 0
    error_message = "Should not create DNS records or a certificate without a domain."
  }
}

run "with_domain" {
  variables {
    domain_name = "ybhov.com"
  }

  assert {
    condition     = output.site_url == "https://ybhov.com" && contains(aws_cloudfront_distribution.site.aliases, "ybhov.com")
    error_message = "Should serve from the custom domain."
  }

  assert {
    condition     = length(aws_route53_record.site) == 2
    error_message = "Should create A and AAAA records."
  }
}

run "access_is_restricted" {
  assert {
    condition = alltrue([
      aws_s3_bucket_public_access_block.site.block_public_acls,
      aws_s3_bucket_public_access_block.site.block_public_policy,
      aws_s3_bucket_public_access_block.site.ignore_public_acls,
      aws_s3_bucket_public_access_block.site.restrict_public_buckets,
    ])
    error_message = "The bucket should block all public access."
  }

  assert {
    condition = anytrue([
      for c in data.aws_iam_policy_document.site_bucket.statement[0].condition :
      c.test == "StringEquals" && c.variable == "AWS:SourceArn" && c.values == tolist([aws_cloudfront_distribution.site.arn])
    ])
    error_message = "Only this CloudFront distribution should be able to read the bucket."
  }

  assert {
    condition = anytrue([
      for c in data.aws_iam_policy_document.deploy_assume.statement[0].condition :
      c.test == "StringEquals" && c.variable == "token.actions.githubusercontent.com:sub" && c.values == tolist(["repo:ybhov/ybhov.com:ref:refs/heads/main"])
    ])
    error_message = "Only the main branch of this repository should be able to deploy."
  }
}
