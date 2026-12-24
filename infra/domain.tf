# Everything here is skipped until var.domain_name is set.

locals {
  domain_count = var.domain_name == null ? 0 : 1
}

data "aws_route53_zone" "site" {
  count = local.domain_count

  name         = var.domain_name
  private_zone = false
}

resource "aws_acm_certificate" "site" {
  count    = local.domain_count
  provider = aws.us_east_1

  domain_name       = var.domain_name
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate_validation" {
  count = local.domain_count

  zone_id         = data.aws_route53_zone.site[0].zone_id
  name            = one(aws_acm_certificate.site[0].domain_validation_options).resource_record_name
  type            = one(aws_acm_certificate.site[0].domain_validation_options).resource_record_type
  records         = [one(aws_acm_certificate.site[0].domain_validation_options).resource_record_value]
  ttl             = 300
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "site" {
  count    = local.domain_count
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.site[0].arn
  validation_record_fqdns = [aws_route53_record.certificate_validation[0].fqdn]
}

resource "aws_route53_record" "site" {
  for_each = var.domain_name == null ? [] : toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.site[0].zone_id
  name    = var.domain_name
  type    = each.value

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}
