output "cluster_name" {
  value = module.eks.cluster_name
}

output "configure_kubectl" {
  description = "Run this after apply to point kubectl at the workshop cluster."
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.region}"
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "ecr_repository_urls" {
  description = "Push targets for each lab's `docker build`/`docker push` step."
  value       = { for name, repo in aws_ecr_repository.this : name => repo.repository_url }
}

output "agent_iam_role_arn" {
  description = "Role the integrated track's `agent` ServiceAccount (namespace `agents`) assumes via EKS Pod Identity."
  value       = aws_iam_role.agent.arn
}

output "chatui_note" {
  value = "Chainlit UI is a ClusterIP Service behind an ALB Ingress; run `kubectl get ingress chainlit-ui` for its public address once the AWS Load Balancer Controller provisions it (can take a couple of minutes after apply)."
}
