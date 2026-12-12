provider "aws" {
  region = var.region
}

# Cluster auth is fetched at apply-time via `aws eks get-token` rather than a
# static token, so kubeconfig-less applies keep working after the token in
# module.eks's data sources would otherwise have expired.
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region]
  }
}

# eks_blueprints_addons installs several addons (AWS Load Balancer Controller,
# metrics-server) via Helm releases, so the helm provider must be configured
# here even though this root module has no helm_release resources of its own.
provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name, "--region", var.region]
    }
  }
}
