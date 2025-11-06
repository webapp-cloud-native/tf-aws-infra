# ============================================
# ROUTE53 DNS CONFIGURATION
# ============================================

# Data source to get the hosted zone
data "aws_route53_zone" "main" {
  name         = var.hosted_zone_name
  private_zone = false
}

# Create A record (alias) pointing to Load Balancer
resource "aws_route53_record" "application" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.subdomain_name
  type    = "A"

  alias {
    name                   = aws_lb.application.dns_name
    zone_id                = aws_lb.application.zone_id
    evaluate_target_health = true
  }
}
