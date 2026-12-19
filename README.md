# AWS EKS Microservices CI/CD

This repository contains Terraform infrastructure, Ansible configuration,
Jenkins pipeline code, Kubernetes manifests, and a three-service web
application. Terraform provisions AWS resources; Ansible installs Jenkins and
its tools; Jenkins builds service images, pushes them to ECR, and applies
updated Deployments to EKS.

## Architecture

```text
Git repository --> Jenkins EC2 --> Amazon ECR
                       |                |
                       +--> Amazon EKS <-+
                              |
                  +-----------+-----------+
                  |           |           |
               Frontend      Auth       Roadmap
                  |           |
             LoadBalancer    MySQL
```

Terraform creates a VPC with public and private subnets in two Availability
Zones, one NAT Gateway, an EKS cluster and managed node group, three ECR
repositories, and a Jenkins EC2 instance in a public subnet. The Jenkins
instance profile grants ECR and EKS access.

## Application

| Component | Technology | Port | Kubernetes service |
| --- | --- | ---: | --- |
| Frontend | Node.js, Express, EJS | 3000 | `frontend-svc` (LoadBalancer, port 80) |
| Auth | Python, Flask, MySQL Connector | 5000 | `auth-svc` (ClusterIP) |
| Roadmap | Java 21, Spring Boot | 8080 | `roadmap-svc` (ClusterIP) |
| MySQL | MySQL StatefulSet | 3306 | `db-headless-svc` (headless) |

The browser uses the Frontend service. The frontend calls Auth at
`/api/auth/signup` and `/api/auth/login`, and Roadmap at `/api/roadmap`. Auth
stores user data in MySQL. The frontend's backend URLs are configured by the
`frontend-config` ConfigMap.

## Repository layout

| Path | Purpose |
| --- | --- |
| `main.tf`, `vars.tf`, `provider.tf`, `backend.tf` | Terraform composition, inputs, AWS provider, and S3 state backend |
| `networking/` | VPC, subnets, internet gateway, NAT Gateway, and routes |
| `eks/` | EKS cluster, managed node group, IAM roles, and ECR repositories |
| `jenkins/` | Jenkins EC2, security group, instance profile, and EKS access |
| `ansible/` | Playbook and role to install Jenkins, Docker, AWS CLI, and `kubectl` |
| `Jenkinsfile` | Change-aware service image builds, ECR pushes, and deployment |
| `k8s-app/frontend/` | Frontend source, Dockerfile, and Node test |
| `k8s-app/auth-service/` | Auth source, Dockerfile, and Python tests |
| `k8s-app/roadmap-service/` | Roadmap source, Dockerfile, and Maven tests |
| `k8s-app/manifests/` | Application and database Deployments, Services, and ConfigMaps |

## Prerequisites and configuration

- AWS account and credentials with permissions to create the required VPC,
  EC2, EKS, IAM, and ECR resources.
- Terraform, Ansible, and Git in the provisioning environment.
- An existing EC2 key pair and access to its private key.
- An S3 bucket for Terraform state. Create it before initializing Terraform;
  review `backend.tf` and update its bucket, key, and region as needed.

Create a local `terraform.tfvars` using the variables in `vars.tf`. Configure
the AWS region, VPC and subnet CIDRs, Availability Zones, cluster and worker
settings, repository names, EC2 key pair, public-key path, and `my_ip`.
`terraform.tfvars` is ignored by Git; do not commit credentials or
environment-specific values. The ECR repository names must match the pipeline:
`devops/frontend`, `devops/auth`, and `devops/roadmap`.

The worker instance type is set to `m7i-flex.large` in `eks/workers.tf`. AWS
currently lists this type as eligible for its Free Plan offer, but eligibility
depends on the account's offer. The local `terraform.tfvars` is not committed;
review its desired/minimum/maximum worker counts before applying. This project
is not a guaranteed free deployment: EKS, NAT Gateway, EC2, Load Balancer,
public IPv4, and data transfer can all incur charges. Standard-support EKS
cluster pricing is currently $0.10 per cluster-hour. Check the [AWS compute
offers](https://aws.amazon.com/free/compute/) and [EKS
pricing](https://aws.amazon.com/eks/pricing/) for your account and region.

## Provision infrastructure

Run from the repository root and review the plan before applying:

```shell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
terraform output
```

Terraform outputs the cluster name and endpoint, ECR repository URLs, and
Jenkins public IP. Keep the region and cluster name consistent with the values
in the `Jenkinsfile` and Ansible configuration.

## Configure Jenkins

Add the Jenkins EC2 public IP and SSH key path to `ansible/inventory`, for
example:

```ini
[jenkins]
<jenkins-public-ip> ansible_user=ubuntu ansible_ssh_private_key_file=<path-to-private-key>
```

Run Ansible from its directory so `ansible.cfg` and the role path are loaded:

```shell
cd ansible
ansible-playbook jenkins-playbook.yaml
```

The role installs Jenkins, Docker, AWS CLI, and `kubectl`. AWS access comes
from the EC2 instance profile, not static AWS keys in the job. Jenkins is
available at `http://<jenkins-public-ip>:8080`; retrieve its initial password
on the instance with:

```shell
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

The Jenkins security group limits SSH and HTTP port 8080 to `my_ip`. Update
that CIDR when your administrator IP changes. A Git provider webhook will not
reach Jenkins unless you provide a separately secured webhook route; use branch
scanning or polling otherwise.

## Jenkins pipeline behavior

Configure Jenkins to use this repository's `Jenkinsfile`. The pipeline:

- Authenticates to ECR and configures `kubectl` for the configured EKS cluster.
- Builds, pushes, and deploys a service when its source changes:
  - `k8s-app/frontend/**` -> `devops/frontend`
  - `k8s-app/auth-service/**` -> `devops/auth`
  - `k8s-app/roadmap-service/**` -> `devops/roadmap`
- Builds all three when the `BUILD_ALL` parameter is enabled.
- Tags images as `v.<Jenkins build number>`.
- Updates the corresponding manifest in the Jenkins workspace with `sed`, then
  runs `kubectl apply` for that Deployment.

The current Jenkinsfile does **not** restrict deployment to `main`. Any branch
that Jenkins builds can push and deploy when a matching service path changes;
`BUILD_ALL` also deploys every service. Only build trusted branches with this
privileged job. An untrusted branch can modify its own Jenkinsfile, so run
pull-request jobs on isolated agents without the EC2 instance profile.

The registry, region, and cluster name are hard-coded in the Jenkinsfile and
must match Terraform. The pipeline does not wait for a Deployment rollout.
ECR repositories use their default tag mutability, and build-number tags may
collide between branch jobs. Review these behaviors before enabling multiple
branches or relying on tags for rollback.

Service Docker builds are configured to run tests: Python `unittest` for Auth,
Maven tests for Roadmap, and `npm test` for Frontend. The current Frontend test
imports `server.js` as an app, but `server.js` starts a listener and does not
export the app; reconcile that test setup before relying on Frontend image
builds.

## Kubernetes deployment

The manifests are in `k8s-app/manifests/`. The tracked database StatefulSet
currently uses node-local `hostPath` storage at `/mnt/mysql`; there is no
tracked PVC, StorageClass, or EBS CSI add-on configuration. Database files may
not follow the pod if it moves to another worker.

The database Secret manifest is not present in the current tree. Create the
`db-secret` Secret before applying manifests; it must contain `DB_PASSWORD`
and `MYSQL_ROOT_PASSWORD`. For example, enter the passwords securely in a
Bash shell and apply the Secret without saving the values in a YAML file:

```shell
read -r -s -p "MySQL application password: " DB_PASSWORD; printf '\n'
read -r -s -p "MySQL root password: " MYSQL_ROOT_PASSWORD; printf '\n'
kubectl create secret generic db-secret \
  --from-literal=DB_PASSWORD="$DB_PASSWORD" \
  --from-literal=MYSQL_ROOT_PASSWORD="$MYSQL_ROOT_PASSWORD" \
  --dry-run=client -o yaml | kubectl apply -f -
unset DB_PASSWORD MYSQL_ROOT_PASSWORD
```

If these credentials were previously stored in the removed manifest, deleting
the file does not erase Git history. Rotate real credentials and treat old
values as exposed.

Configure local cluster access and apply the manifests:

```shell
aws eks update-kubeconfig --region <aws-region> --name <cluster-name>
kubectl apply -f k8s-app/manifests/
```

The deployment image references in the manifests are initial `v1` tags. Run
Jenkins with `BUILD_ALL` enabled to build, push, and apply all three current
images. The frontend currently falls back to the hard-coded session secret
`change-me-in-k8s` unless `SESSION_SECRET` is set; do not use that default for
a public or production deployment.

Useful checks:

```shell
kubectl get nodes
kubectl get pods,services
kubectl get statefulset
kubectl rollout status deployment/frontend-deployment
kubectl rollout status deployment/auth-deployment
kubectl rollout status deployment/roadmap-deployment
kubectl get service frontend-svc
```

`frontend-svc` is a `LoadBalancer`; use its external address to open the
application. Auth, Roadmap, and MySQL are internal to the cluster.

## Security, reliability, and cleanup

- Jenkins has EKS cluster-admin permissions. This is broader than a pipeline
  normally needs; use namespace-scoped least privilege before production use.
- MySQL uses one replica and node-local `hostPath`; it is suitable only for a
  disposable demo. Back up important data and use durable storage or a managed
  database for persistent workloads.
- The frontend session secret has a development fallback. Provide a strong
  secret through a Kubernetes Secret or managed secret store.
- To avoid continuing AWS charges, review and destroy Terraform-managed
  resources when finished:

  ```shell
  terraform destroy
  ```

  Review the destroy plan before confirming. The S3 backend bucket is not
  deleted by Terraform.
