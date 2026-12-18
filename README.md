# AWS EKS and Jenkins Infrastructure

Terraform provisions an AWS environment for a Jenkins server and an Amazon EKS
cluster. Ansible installs Jenkins and its supporting tools on the EC2 instance.

> **Project status:** This repository currently provisions the infrastructure
> and configures Jenkins. It does not yet include a Jenkins pipeline definition,
> application source code, or Kubernetes application manifests, so it is not an
> end-to-end application CI/CD pipeline yet.

## Architecture

- A VPC with public and private subnets across two Availability Zones.
- An internet gateway and a NAT gateway for network egress.
- An EKS cluster with a managed node group in the private subnets.
- An ECR repository with image scanning on push.
- A Jenkins EC2 instance in a public subnet, configured with Ansible.
- An EC2 instance profile that grants Jenkins ECR access and EKS cluster access.

The current networking setup uses one NAT gateway. This is suitable for a
learning/demo environment, but is a single point of failure for private-subnet
egress.

## Repository layout

| Path | Purpose |
| --- | --- |
| `main.tf` | Connects the networking, EKS, and Jenkins Terraform modules |
| `networking/` | VPC, subnets, gateways, and route tables |
| `eks/` | EKS cluster, managed node group, ECR repository, and outputs |
| `jenkins/` | Jenkins EC2 instance, security group, IAM role, and EKS access |
| `ansible/` | Playbook and role for installing Jenkins and its tools |
| `backend.tf` | S3 remote state backend configuration |

## Prerequisites

- An AWS account and AWS credentials configured for Terraform.
- Terraform and Ansible installed locally.
- An EC2 key pair and access to its private key.
- An S3 bucket for Terraform state. Create it before initializing Terraform;
  enable bucket versioning, encryption, and public access blocking.

## Configure

1. Update `backend.tf` with the name and region of your state bucket. The bucket
   must already exist before running `terraform init`.
2. Create a local `terraform.tfvars` file with values for the variables in
   `vars.tf`. This file is ignored by Git; do not commit personal IP addresses,
   account-specific values, or credentials.
3. Set `my_ip` to your public IP in CIDR notation (for example,
   `203.0.113.10/32`) and provide an existing EC2 key pair name and public-key
   path.

## Provision infrastructure

Run these commands from the repository root:

```shell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. Terraform outputs the cluster name and
endpoint, ECR repository URL, and Jenkins public IP.

## Configure Jenkins

The Ansible playbook installs Jenkins, Docker, the AWS CLI, and `kubectl` on the
EC2 instance. The instance profile supplies AWS credentials; do not put AWS
access keys on the instance or in Jenkins jobs.

Before exposing this environment beyond a private demo, restrict access to the
Jenkins web interface and review the EKS permissions granted to Jenkins.

## Clean up

When finished, remove the Terraform-managed AWS resources to avoid ongoing
charges:

```shell
terraform destroy
```

Terraform state stored in the S3 backend is not deleted by this command.
