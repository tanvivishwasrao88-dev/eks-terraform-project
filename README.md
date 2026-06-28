# AWS EKS Infrastructure Automation with Terraform

> **Production-ready Kubernetes platform on AWS** — fully automated using Terraform IaC, with multi-AZ high availability, secrets encryption, auto-scaling, and a GitHub Actions CI/CD pipeline.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        AWS — ap-south-1 (Mumbai)                │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                  VPC  10.0.0.0/16                        │   │
│  │                                                          │   │
│  │   ┌──────────────┐ ┌──────────────┐ ┌──────────────┐   │   │
│  │   │   AZ-1a      │ │   AZ-1b      │ │   AZ-1c      │   │   │
│  │   │              │ │              │ │              │   │   │
│  │   │ Public  /24  │ │ Public  /24  │ │ Public  /24  │   │   │
│  │   │  [NAT GW]    │ │  [NAT GW]    │ │  [NAT GW]    │   │   │
│  │   │              │ │              │ │              │   │   │
│  │   │ Private /24  │ │ Private /24  │ │ Private /24  │   │   │
│  │   │ [EKS Node]   │ │ [EKS Node]   │ │ [EKS Node]   │   │   │
│  │   └──────────────┘ └──────────────┘ └──────────────┘   │   │
│  │                                                          │   │
│  │            ┌──────────────────────────┐                 │   │
│  │            │   EKS Control Plane      │                 │   │
│  │            │   (AWS Managed)          │                 │   │
│  │            │   Kubernetes v1.29       │                 │   │
│  │            └──────────────────────────┘                 │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
│   S3 (Remote State)    DynamoDB (State Lock)    KMS (Encryption) │
└─────────────────────────────────────────────────────────────────┘
```

---

## Key Features

| Feature | Implementation |
|---|---|
| **Multi-AZ HA** | 3 private subnets across 3 AZs; NAT Gateway per AZ |
| **Secrets Encryption** | KMS key with automatic rotation |
| **Auto-scaling** | Managed node group (1–4 nodes) + HPA (2–8 pods) |
| **Remote State** | S3 backend + DynamoDB state locking |
| **Control Plane Logs** | All 5 log types → CloudWatch (30-day retention) |
| **Core Add-ons** | VPC CNI, CoreDNS, kube-proxy, EBS CSI Driver |
| **CI/CD** | GitHub Actions — validate → plan (PR comment) → apply |
| **Security** | Private nodes, least-privilege IAM, security groups |

---

## Project Structure

```
eks-terraform-project/
├── main.tf                         # Root module — wires everything together
├── variables.tf                    # Input variable definitions
├── outputs.tf                      # Post-apply output values
├── modules/
│   ├── vpc/                        # VPC, subnets, IGW, NAT, route tables
│   ├── eks/                        # Cluster, node group, KMS, add-ons, logs
│   └── iam/                        # IAM roles for cluster + nodes + autoscaler
├── environments/
│   └── dev/
│       └── terraform.tfvars        # Dev environment variable values
├── k8s/
│   └── sample-app.yaml             # Deployment, Service, HPA, ResourceQuota
└── .github/
    └── workflows/
        └── terraform.yml           # CI/CD pipeline
```

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6.0
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) v2 configured (`aws configure`)
- [kubectl](https://kubernetes.io/docs/tasks/tools/) >= 1.29
- AWS account with permissions for EKS, VPC, IAM, S3, DynamoDB, KMS, CloudWatch

---

## Quick Start

### 1 — Bootstrap Remote State (one-time)

```bash
# Create S3 bucket for Terraform state
aws s3api create-bucket \
  --bucket eks-terraform-state-tanvi \
  --region ap-south-1 \
  --create-bucket-configuration LocationConstraint=ap-south-1

# Enable versioning (allows state rollback)
aws s3api put-bucket-versioning \
  --bucket eks-terraform-state-tanvi \
  --versioning-configuration Status=Enabled

# Create DynamoDB table for state locking
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

### 2 — Initialise and Deploy

```bash
git clone https://github.com/<your-username>/eks-terraform-project
cd eks-terraform-project

terraform init
terraform validate
terraform fmt -recursive

terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply -var-file="environments/dev/terraform.tfvars"
```

> Provisioning takes **10–15 minutes** (EKS control plane creation).

### 3 — Connect kubectl

```bash
aws eks update-kubeconfig --region ap-south-1 --name eks-platform-dev

kubectl get nodes       # Verify 2 worker nodes are Ready
kubectl get pods -A     # Verify core add-ons are Running
```

### 4 — Deploy Sample Application

```bash
kubectl apply -f k8s/sample-app.yaml

# Watch pods come up
kubectl get pods -n sample-app -w

# Get the load balancer URL
kubectl get svc -n sample-app
```

---

## CI/CD Pipeline

| Trigger | Action |
|---|---|
| Pull Request opened | Validate + Plan; plan posted as PR comment |
| Merge to `main` | Apply to dev (requires manual approval in GitHub Environments) |

**Setup:** Add `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` as GitHub Actions secrets.

---

## Tear Down

```bash
# Remove K8s resources first (ensures AWS LB is deleted before VPC)
kubectl delete -f k8s/sample-app.yaml

# Destroy all Terraform-managed infrastructure
terraform destroy -var-file="environments/dev/terraform.tfvars"
```

---

## Technologies Used

`Terraform 1.6` · `AWS EKS 1.29` · `AWS VPC` · `IAM` · `KMS` · `S3` · `DynamoDB` · `CloudWatch` · `Kubernetes` · `GitHub Actions`

---

## Author

**Tanvi Vishwasrao** | Data Center Operations | Mumbai, India  
AWS WBLP Technician · B.Sc. Computer Science (SPPU)
