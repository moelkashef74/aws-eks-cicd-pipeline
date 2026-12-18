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
variable "vpc_id" {
  description = "ID of the VPC where the EC2 instance will be launched"
  type        = string
}
variable "my_ip" {
  description = "Your IP address for SSH access"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}
variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}
variable "cluster_arn" {
  description = "ARN of the EKS cluster"
  type        = string
}
variable "repository_arns" {
  description = "ARNs of the ECR repositories Jenkins can access"
  type        = list(string)
}

