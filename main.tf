variable "function_name" {
  type    = string
  default = "RetrieveUserData"
}

resource "aws_dynamodb_table" "users" {
  name         = "UserData"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "userId"
  attribute {
    name = "userId"
    type = "S"
  }
}

data "archive_file" "fn" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/.build/function.zip"
  excludes    = ["test.mjs"]
}

resource "aws_iam_role" "fn" {
  name = "${var.function_name}-role"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "lambda.amazonaws.com" } }]
  })
}

resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.fn.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Secret mission: least-privilege INLINE policy (only GetItem, only this table) instead of DynamoDBReadOnlyAccess
resource "aws_iam_role_policy" "ddb" {
  name = "UserDataGetItemOnly"
  role = aws_iam_role.fn.id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = ["dynamodb:GetItem"], Resource = aws_dynamodb_table.users.arn }]
  })
}

resource "aws_lambda_function" "fn" {
  function_name    = var.function_name
  role             = aws_iam_role.fn.arn
  runtime          = "nodejs20.x"
  handler          = "index.handler"
  filename         = data.archive_file.fn.output_path
  source_code_hash = data.archive_file.fn.output_base64sha256
  environment {
    variables = { TABLE_NAME = aws_dynamodb_table.users.name }
  }
}

output "function_name" { value = aws_lambda_function.fn.function_name }
output "role_name" { value = aws_iam_role.fn.name }
output "table_arn" { value = aws_dynamodb_table.users.arn }
