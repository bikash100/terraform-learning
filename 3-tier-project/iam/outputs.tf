output "codebuild_role_arn" {
  value = aws_iam_role.codebuild.arn
}

output "codepipeline_role_arn" {
  value = aws_iam_role.codepipeline.arn
}

output "codedeploy_role_arn" {
  value = aws_iam_role.codedeploy.arn
}

output "ec2_role_arn" {
  value = aws_iam_role.ec2.arn
}

output "ec2_profile_name" {
  value = aws_iam_instance_profile.ec2_profile.name
}