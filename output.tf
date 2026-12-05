output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "eks-endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks-arn" {
  value = module.eks.cluster_arn
}