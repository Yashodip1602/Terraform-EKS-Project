# Terraform EKS Project

Terraform configuration for provisioning an Amazon EKS cluster and its supporting network in AWS. The infrastructure is composed from the community `terraform-aws-modules/vpc/aws` and `terraform-aws-modules/eks/aws` modules.

## What It Creates

- An AWS VPC with CIDR `10.0.0.0/16` across three Availability Zones in `ap-south-1`.
- Three public, three private, and three intra subnets. The EKS worker subnets are private; intra subnets are assigned to the EKS control-plane networking configuration.
- A NAT gateway and a VPN gateway enabled on the VPC module.
- An EKS cluster named `Terraform-eks`, using Kubernetes `1.33` by default, with public endpoint access enabled.
- EKS-managed VPC CNI, kube-proxy, and CoreDNS add-ons, each configured to use the most recent compatible version.
- One EKS managed node group using `t3.small` Spot capacity, with desired size 1 and bounds of 1 to 2 nodes.
- Terraform outputs for the VPC ID, subnet IDs, EKS cluster endpoint, and cluster ARN.

Most names, CIDRs, subnet lists, the environment tag, and the Kubernetes version are defined as Terraform input variables in `variables.tf`. The AWS region is currently set directly in `provider.tf`.

## Architecture

```mermaid
flowchart TB
    Operator[Operator / kubectl]
    Internet[Internet]
    subgraph AWS["AWS ap-south-1"]
        subgraph VPC["VPC 10.0.0.0/16"]
            Public["Public subnets\n10.0.101.0/24 - 10.0.103.0/24"]
            Private["Private subnets\n10.0.1.0/24 - 10.0.3.0/24"]
            Intra["Intra subnets\n10.0.10.0/24 - 10.0.12.0/24"]
            EKS["EKS cluster\nPublic API endpoint enabled"]
            Nodes["Managed node group\nt3.medium Spot, 1-2 nodes"]
            NAT[NAT gateway]
            VPN[VPN gateway enabled]
            Public --- NAT
            Private --> Nodes
            Intra --> EKS
            EKS --> Nodes
            Private --> NAT
            VPC -. configured with .-> VPN
        end
    end
    Operator -->|HTTPS / Kubernetes API| EKS
    Internet --> Public
```

## Provisioning Flow

```mermaid
flowchart LR
    A[Configure AWS credentials] --> B[terraform init]
    B --> C[terraform validate]
    C --> D[terraform plan]
    D --> E{Review plan}
    E -->|Approved| F[terraform apply]
    E -->|Needs changes| G[Update variables or configuration]
    G --> C
    F --> H[Read Terraform outputs]
    H --> I[Configure kubectl]
    I --> J[Verify cluster and nodes]
    J --> K[terraform destroy when finished]
```

## Prerequisites

- An AWS account with permissions to create and manage VPC, IAM, and EKS resources.
- AWS credentials configured for the shell or execution environment that runs Terraform.
- Terraform installed. The project requires AWS provider version `>= 6.59.0, < 7.0`; use the checked-in `.terraform.lock.hcl` to keep provider selections reproducible.
- AWS CLI and `kubectl` for accessing the cluster after creation.

## Deploy

Run these commands from the repository root:

```sh
terraform init
terraform validate
terraform plan
terraform apply
```

Review the plan before applying. To override defaults, create a local `*.tfvars` file (ignored by Git) or pass values using `-var`, for example:

```sh
terraform plan -var='environment=dev'
```

After the apply completes, configure `kubectl` using the cluster name and region:

```sh
aws eks update-kubeconfig --region ap-south-1 --name Terraform-eks
kubectl get nodes
kubectl get pods --all-namespaces
```

Terraform also exposes the created values directly:

```sh
terraform output
```

## Tear Down

Remove the resources managed by the current Terraform workspace when they are no longer needed:

```sh
terraform destroy
```

Review the destroy plan before confirming. EKS clusters, NAT gateways, and other running AWS resources can incur charges; Spot capacity can also be interrupted by AWS.

## State and Secrets

Terraform state can contain sensitive infrastructure details. This repository ignores local state, Terraform working directories, plans, and variable files. Do not commit state files or credentials. For shared or production use, configure a secured remote state backend with access control, encryption, and locking before collaborating; no remote backend is currently configured in this project.