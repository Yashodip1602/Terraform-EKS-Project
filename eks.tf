module "eks" {
  source  = "terraform-aws-modules/eks/aws"
#   version = "~> 21.0"

    # cluster-info
  name               = var.eks-name
  kubernetes_version = var.eks-version

    # cluster endpoint public access
    endpoint_public_access = true

  compute_config = {
    enabled    = true
    node_pools = ["general-purpose"]
  }

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

#   control-plane network
  control_plane_subnet_ids = module.vpc.intra_subnets

#   cluster addons
    addons = {
        vpc-cni = {
            most_recent = true
        }

        kube-proxy = {
            most_recent = true
        }

        coredns = {
            most_recent = true
        }
    }

#   Workers
    # eks_managed_node_groups = {
    #     default = {
    #         name = "default-node-groups"
    #         instance_types = ["t3.medium"]
            
    #         min_size = 1
    #         max_size = 2
    #         desired_size = 1

    #         attach_cluster_primary_security_group = true
    #     }
    # }

    eks_managed_node_groups = {
        terraform-eks-proj = {
            instance_types = ["t3.small"]

            min_size = 1
            max_size = 2
            desired_size = 1

            capacity_type = "SPOT"

            attach_cluster_primary_security_group = true
        }
    }
    
    # tags
  tags = {
    Terraform   = "true"
    Environment = var.environment
  }
}
