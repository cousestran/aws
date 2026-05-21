# WAF Module - Creates Web Application Firewall with managed rules

# IP Set for rate limiting (example)
resource "aws_wafv2_ip_set" "rate_limit" {
  name               = "${var.project_name}-rate-limit-ip-set"
  description        = "IP set for rate limiting"
  scope              = "CLOUDFRONT"
  ip_address_version = "IPV4"

  addresses = ["0.0.0.0/0"] # Update with specific IPs if needed

  tags = {
    Name        = "${var.project_name}-rate-limit-ip-set"
    Environment = var.environment
  }
}

# WAF Web ACL
resource "aws_wafv2_web_acl" "web_app" {
  name        = "${var.project_name}-web-acl"
  description = "WAF Web ACL for ${var.project_name}"
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  # Rate limiting rule
  rule {
    name     = "${var.project_name}-rate-limit-rule"
    priority = 1

    override_action {
      none {}
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name               = "${var.project_name}-rate-limit-metric"
      sampled_requests_enabled   = true
    }
  }

  # AWS Managed Rules - Common Rule Set
  rule {
    name     = "${var.project_name}-aws-common-rule-set"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"

        # Exclude specific rules if needed
        # excluded_rule {
        #   name = "NoUserAgent_HEADER"
        # }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name               = "${var.project_name}-aws-common-rule-set-metric"
      sampled_requests_enabled   = true
    }
  }

  # AWS Managed Rules - Known Bad Inputs Rule Set
  rule {
    name     = "${var.project_name}-aws-known-bad-inputs-rule-set"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name               = "${var.project_name}-aws-known-bad-inputs-rule-set-metric"
      sampled_requests_enabled   = true
    }
  }

  # AWS Managed Rules - SQL Injection Rule Set
  rule {
    name     = "${var.project_name}-aws-sqli-rule-set"
    priority = 4

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name               = "${var.project_name}-aws-sqli-rule-set-metric"
      sampled_requests_enabled   = true
    }
  }

  # AWS Managed Rules - Linux Rule Set
  rule {
    name     = "${var.project_name}-aws-linux-rule-set"
    priority = 5

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesLinuxRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name               = "${var.project_name}-aws-linux-rule-set-metric"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name               = "${var.project_name}-web-acl-metric"
    sampled_requests_enabled   = true
  }

  tags = {
    Name        = "${var.project_name}-web-acl"
    Environment = var.environment
  }
}

# Associate WAF with CloudFront
resource "aws_wafv2_web_acl_association" "web_app" {
  resource_arn = "arn:aws:cloudfront::${data.aws_caller_identity.current.account_id}:distribution/${var.cloudfront_distribution_id}"
  web_acl_arn  = aws_wafv2_web_acl.web_app.arn
}

data "aws_caller_identity" "current" {}
