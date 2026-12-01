variable "vpc_cidr_block" {
    description = "CIDR block for the VPC"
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