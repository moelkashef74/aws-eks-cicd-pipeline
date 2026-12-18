variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string

}
variable "aws_region" {
  description = "aws region"
  type        = string

}
variable "public_subnet_cidr_block" {
  description = "CIDR block for the public subnets"
  type        = list(string)

}
variable "private_subnet_cidr_block" {
  description = "CIDR block for the private subnets"
  type        = list(string)

}
variable "azs" {
  description = "Availability zones for the public subnets"
  type        = list(string)

}
##########################################################################
variable "cluster_name" {
  description = "name of eks cluster"
  type        = string
}
variable "worker_desired_capacity" {
  description = "desired capacity of worker nodes"
  type        = number
}
variable "worker_max_size" {
  description = "maximum size of worker nodes"
  type        = number
}
variable "worker_min_size" {
  description = "minimum size of worker nodes"
  type        = number
}
variable "worker_max_unavailable" {
  description = "maximum number of worker nodes that can be unavailable during an update"
  type        = number
}
variable "ecr_repository_name" {
  description = "name of the ECR repository"
  type        = list(string)
}
variable "kubernetes_version" {
  description = "version of Kubernetes to use"
  type        = string
}
########################################################
variable "jenkins_instance_type" {
  description = "EC2 instance type for Jenkins server"
  type        = string
}

variable "key_pair_name" {
  description = "Name of the key pair to use for the EC2 instance"
  type        = string
}
variable "public_key_path" {
  description = "Path to the public key file for the key pair"
  type        = string
}
variable "jenkins_root_volume_size" {
  description = "Size of the root volume in GB"
  type        = number
}
variable "my_ip" {
  description = "Your IP address for SSH access"
  type        = string
}