module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = var.vpc-name
  cidr = var.vpc-cidr

  azs             = var.vpc-azs
  private_subnets = var.vpc-private_subnets
  public_subnets  = var.vpc-public_subnets
  intra_subnets = var.vpc-intra_subnets

  enable_nat_gateway = true
  enable_vpn_gateway = true

  tags = {
    Terraform = "true"
    Environment = var.environment
  }
}
