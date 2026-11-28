resource "aws_iam_role" "sfn" {
  name = "cs-sfn-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "states.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "sfn" {
  role = aws_iam_role.sfn.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "lambda:InvokeFunction", Resource = [for f in aws_lambda_function.fn : f.arn] },
      { Effect = "Allow", Action = "sns:Publish", Resource = aws_sns_topic.approvals.arn }
    ]
  })
}

resource "aws_sfn_state_machine" "cs" {
  name     = "cloudsentinel"
  role_arn = aws_iam_role.sfn.arn
  definition = jsonencode({
    StartAt = "Enrich"
    States = {
      Enrich  = { Type = "Task", Resource = aws_lambda_function.fn["enrich"].arn, ResultPath = "$.finding", Next = "Analyze" }
      Analyze = { Type = "Task", Resource = aws_lambda_function.fn["analyze"].arn, ResultPath = "$.analysis", Next = "Score" }
      Score   = { Type = "Task", Resource = aws_lambda_function.fn["score"].arn, ResultPath = "$.score", Next = "Decide" }
      Decide = {
        Type    = "Choice"
        Choices = [{ Variable = "$.score.requires_approval", BooleanEquals = true, Next = "Notify" }]
        Default = "Remediate"
      }
      Remediate = { Type = "Task", Resource = aws_lambda_function.fn["remediate_s3"].arn, ResultPath = "$.action", Next = "Audit" }
      Notify = {
        Type       = "Task"
        Resource   = "arn:aws:states:::sns:publish"
        ResultPath = "$.notify"
        Next       = "Audit"
        Parameters = {
          TopicArn    = aws_sns_topic.approvals.arn
          "Message.$" = "States.Format('Approval needed: {} score {}', $.finding.resource_id, $.score.score)"
        }
      }
      Audit = { Type = "Task", Resource = aws_lambda_function.fn["audit"].arn, End = true }
    }
  })
}
