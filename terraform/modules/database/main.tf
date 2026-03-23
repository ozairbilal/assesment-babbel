# DynamoDB Tables for URL Shortener

resource "aws_dynamodb_table" "urls" {
  name           = "${var.environment}-url-shortener-urls"
  billing_mode   = var.billing_mode
  hash_key       = "shortCode"

  attribute {
    name = "shortCode"
    type = "S"
  }

  ttl {
    attribute_name = "expiresAt"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = var.enable_point_in_time_recovery
  }

  tags = {
    Name        = "${var.environment}-url-shortener-urls"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_dynamodb_table" "analytics" {
  name           = "${var.environment}-url-shortener-analytics"
  billing_mode   = var.billing_mode
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "shortCode"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "S"
  }

  global_secondary_index {
    name            = "shortCode-timestamp-index"
    hash_key        = "shortCode"
    range_key       = "timestamp"
    projection_type = "ALL"
  }

  ttl {
    attribute_name = "ttl"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = var.enable_point_in_time_recovery
  }

  tags = {
    Name        = "${var.environment}-url-shortener-analytics"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
