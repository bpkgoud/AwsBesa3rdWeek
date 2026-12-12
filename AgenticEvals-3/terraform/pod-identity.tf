data "aws_caller_identity" "current" {}

# Covers every AWS API the integrated track's customer-agent/orchestrator
# pods call directly: Bedrock model invocation (100-strands-bedrock),
# AgentCore Memory/Code Interpreter/Browser (memory.py, sandbox_tools.py),
# and the dual Langfuse+X-Ray trace export (telemetry.py, 550-evaluation).
data "aws_iam_policy_document" "agent" {
  statement {
    sid = "BedrockModelInvocation"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = ["*"]
  }

  statement {
    sid       = "AgentCoreRuntime"
    actions   = ["bedrock-agentcore:*"]
    resources = ["*"]
  }

  statement {
    sid = "XRayTraceExport"
    actions = [
      "xray:PutTraceSegments",
      "xray:PutSpans",
      "xray:PutSpansForIndexing",
      "xray:GetSamplingRules",
      "xray:GetSamplingTargets",
    ]
    resources = ["*"]
  }

  statement {
    sid = "AgentCoreObservabilityLogs"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
    ]
    resources = [
      "arn:aws:logs:${var.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/bedrock-agentcore/*",
    ]
  }
}

resource "aws_iam_role" "agent" {
  name = "${var.cluster_name}-agent"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "agent" {
  name   = "agentcore-access"
  role   = aws_iam_role.agent.id
  policy = data.aws_iam_policy_document.agent.json
}

# Binds the `agent` ServiceAccount (namespace `agents`) to the role above via
# EKS Pod Identity — the `eks-pod-identity-agent` addon enabled in eks.tf is
# what makes pods pick this up, no IRSA/OIDC annotation needed on the pod
# spec.
resource "aws_eks_pod_identity_association" "agent" {
  cluster_name    = module.eks.cluster_name
  namespace       = kubernetes_namespace.agents.metadata[0].name
  service_account = kubernetes_service_account.agent.metadata[0].name
  role_arn        = aws_iam_role.agent.arn
}
