{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": ${jsonencode(producer_arns)}
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
