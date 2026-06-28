# environments/dev/terraform.tfvars
# Dev environment — cost-optimised sizing, public API endpoint allowed

aws_region   = "ap-south-1"
project_name = "eks-platform"
environment  = "dev"

vpc_cidr             = "10.0.0.0/16"
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

cluster_version     = "1.32"
node_instance_types = ["t3.medium"]
node_desired_size   = 2
node_min_size       = 1
node_max_size       = 4
