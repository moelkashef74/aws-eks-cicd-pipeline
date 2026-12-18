variable "cluster_name" {
  description = "name of eks cluster"
  type        = string
}
variable "private_subnet_ids" {
  description = "list of private subnet ids"
  type        = list(string)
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