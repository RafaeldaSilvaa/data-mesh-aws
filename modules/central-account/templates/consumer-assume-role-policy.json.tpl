{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": ${jsonencode(consumer_arns)}
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
