terraform {
  required_providers {
    aws     = { source = "hashicorp/aws", version = "~> 5.0" }
    archive = { source = "hashicorp/archive" }
    random  = { source = "hashicorp/random" }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  default = "ap-south-1"
}

variable "bedrock_region" {
  default = "us-east-1"
}

variable "model_id" {
  description = "Exact Bedrock model ID from the console"
}

variable "lab_data_tag" {
  description = "PII -> approval path (score 75), none -> auto-remediate (score 25)"
  default     = "PII"
}

resource "aws_dynamodb_table" "findings" {
  name         = "cs-findings"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "finding_id"
  range_key    = "ts"

  attribute {
    name = "finding_id"
    type = "S"
  }

  attribute {
    name = "ts"
    type = "N"
  }
}

resource "aws_sns_topic" "approvals" {
  name = "cs-approvals"
}
