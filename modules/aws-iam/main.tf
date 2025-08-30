resource "aws_iam_role" "this" {
  name               = var.name
  assume_role_policy = var.assume_role_policy
  description        = var.description
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_policy" "custom" {
  count = var.custom_policy != null ? 1 : 0

  name        = "${var.name}-policy"
  description = "Política personalizada para ${var.name}"
  policy      = var.custom_policy
  tags        = var.tags
}

resource "aws_iam_role_policy_attachment" "custom" {
  count = var.custom_policy != null ? 1 : 0

  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.custom[0].arn
}