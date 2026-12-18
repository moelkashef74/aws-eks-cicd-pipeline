module "networking" {
  source                    = "./networking"
  vpc_cidr_block            = var.vpc_cidr_block
  public_subnet_cidr_block  = var.public_subnet_cidr_block
  private_subnet_cidr_block = var.private_subnet_cidr_block
  azs                       = var.azs
}

module "eks" {
  source                  = "./eks"
  depends_on              = [module.networking]
  cluster_name            = var.cluster_name
  private_subnet_ids      = module.networking.private_subnet_ids
  worker_desired_capacity = var.worker_desired_capacity
  worker_max_size         = var.worker_max_size
  worker_min_size         = var.worker_min_size
  worker_max_unavailable  = var.worker_max_unavailable
  ecr_repository_name     = var.ecr_repository_name
  kubernetes_version      = var.kubernetes_version
}
module "jenkins" {
  source                   = "./jenkins"
  jenkins_instance_type    = var.jenkins_instance_type
  key_pair_name            = var.key_pair_name
  public_key_path          = var.public_key_path
  jenkins_root_volume_size = var.jenkins_root_volume_size
  vpc_id                   = module.networking.vpc_id
  my_ip                    = var.my_ip
  public_subnet_ids        = module.networking.public_subnet_ids
  cluster_name             = module.eks.cluster_name
  cluster_arn              = module.eks.cluster_arn
  repository_arns          = module.eks.repository_arns
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "repository_url" {
  value = module.eks.repository_url
}

output "jenkins_ec2_ip" {
  value = module.jenkins.jenkins_ec2_ip
}
output "repository_arns" {
  value = module.eks.repository_arns
}