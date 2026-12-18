output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_arn" {
  value = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "repository_url" {
  value = aws_ecr_repository.main[*].repository_url
}

output "repository_arns" {
  value = aws_ecr_repository.main[*].arn
}