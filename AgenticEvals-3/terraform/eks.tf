module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.24"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Public endpoint is fine for a workshop cluster; tighten to
  # endpoint_public_access_cidrs or endpoint_private_access-only for anything
  # longer-lived than the training.
  endpoint_public_access = true

  # Grants the applying principal (workshop operator) a cluster-admin access
  # entry automatically — no separate aws-auth ConfigMap wrangling.
  enable_cluster_creator_admin_permissions = true

  addons = {
    coredns                = {}
    kube-proxy             = {}
    vpc-cni                = {}
    eks-pod-identity-agent = {}

    # No dedicated IRSA/pod-identity role: the controller's pods run under
    # the node's instance profile, which is why AmazonEBSCSIDriverPolicy is
    # attached to the general node group's role below. Fine for a workshop
    # cluster; a long-lived cluster should scope this to a pod identity
    # association instead.
    aws-ebs-csi-driver = {
      most_recent = true
    }
  }

  eks_managed_node_groups = merge(
    {
      general = {
        instance_types = var.general_node_instance_types
        capacity_type  = "ON_DEMAND"

        min_size     = var.general_node_min_size
        max_size     = var.general_node_max_size
        desired_size = var.general_node_desired_size

        iam_role_additional_policies = {
          AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        }

        labels = {
          workload = "general"
        }

        tags = var.tags
      }
    },
    var.enable_neuron_node_group ? {
      neuron = {
        # AL2023 Neuron AMI ships the Neuron driver/runtime and device
        # plugin prerequisites for Inferentia2 instances.
        ami_type       = "AL2023_x86_64_NEURON"
        instance_types = var.neuron_instance_types
        capacity_type  = "ON_DEMAND"

        min_size     = var.neuron_node_min_size
        max_size     = var.neuron_node_max_size
        desired_size = var.neuron_node_desired_size

        labels = {
          workload                     = "neuron"
          "aws.amazon.com/neuron-node" = "true"
        }

        # Keeps everything except the vLLM server (which must carry the
        # matching toleration) off this node group.
        taints = {
          neuron = {
            key    = "aws.amazon.com/neuron"
            value  = "true"
            effect = "NO_SCHEDULE"
          }
        }

        tags = var.tags
      }
    } : {}
  )

  tags = var.tags
}
