variable "environment" {
  default = "dev"
  type = string
}

variable "vpc-name" {
  default = "Terraform-eks-project"
  type = string
}

variable "vpc-cidr" {
  default = "10.0.0.0/16"
  type = string
}

variable "vpc-azs" {
  default = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  type = list(string)
}

variable "vpc-private_subnets" {
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  type = list(string)
}

variable "vpc-public_subnets" {
  default = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  type = list(string)
}

# EKS
variable "eks-name" {
  default = "Terraform-eks"
  type = string
}

variable "eks-version" {
  default = "1.33"
  type = string
}

variable "vpc-intra_subnets" {
  default = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
  type = list(string)
}