locals {
  fns = ["enrich", "analyze", "score", "remediate_s3", "audit"]
}

resource "aws_iam_role" "lambda" {
  name = "cs-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "lambda" {
  role = aws_iam_role.lambda.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["logs:*"], Resource = "*" },
      { Effect = "Allow", Action = ["dynamodb:PutItem"], Resource = aws_dynamodb_table.findings.arn },
      { Effect = "Allow", Action = ["bedrock:InvokeModel"], Resource = "*" },
      {
        Effect   = "Allow"
        Action   = ["s3:GetBucketTagging", "s3:GetBucketPublicAccessBlock", "s3:PutBucketPublicAccessBlock"]
        Resource = "arn:aws:s3:::*"
      }
    ]
  })
}

data "archive_file" "zip" {
  for_each    = toset(local.fns)
  type        = "zip"
  source_dir  = "${path.module}/../lambdas/${each.key}"
  output_path = "${path.module}/build/${each.key}.zip"
}

resource "aws_lambda_function" "fn" {
  for_each         = toset(local.fns)
  function_name    = "cs-${each.key}"
  role             = aws_iam_role.lambda.arn
  handler          = "handler.handler"
  runtime          = "python3.12"
  timeout          = 30
  filename         = data.archive_file.zip[each.key].output_path
  source_code_hash = data.archive_file.zip[each.key].output_base64sha256

  environment {
    variables = {
      TABLE          = aws_dynamodb_table.findings.name
      MODEL_ID       = var.model_id
      BEDROCK_REGION = var.bedrock_region
    }
  }
}
