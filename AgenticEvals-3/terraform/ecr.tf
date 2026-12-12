# One repo per image referenced across the labs' k8s.yaml files (tags vary
# per lab — strands, langfuse, milvus, milvus-memory, mcp, knowledge-graph,
# bedrock, agentcore-memory, managed-tools, evaluation — but the repository
# names below are the full, fixed set every `docker push` in the workshop
# targets).
locals {
  ecr_repositories = toset([
    "customer-agent",
    "mcp-server",
    "order-agent",
    "product-agent",
    "orchestrator-agent",
    "sandbox-agent",
  ])
}

resource "aws_ecr_repository" "this" {
  for_each = local.ecr_repositories

  name                 = each.key
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  # Workshop clusters get torn down often; don't block `terraform destroy` on
  # leftover images.
  force_delete = true

  tags = var.tags
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Expire untagged images after 7 days"
      selection = {
        tagStatus   = "untagged"
        countType   = "sinceImagePushed"
        countUnit   = "days"
        countNumber = 7
      }
      action = { type = "expire" }
    }]
  })
}
