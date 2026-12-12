# Self-managed track labs deploy into the `default` namespace (see
# modules/ui/agents_registry.py — customer-agent.default.svc.cluster.local).
# Only the integrated track needs its own namespace, since every one of its
# k8s.yaml manifests sets `namespace: agents` and `serviceAccountName: agent`.
resource "kubernetes_namespace" "agents" {
  metadata {
    name = "agents"
  }
}

resource "kubernetes_service_account" "agent" {
  metadata {
    name      = "agent"
    namespace = kubernetes_namespace.agents.metadata[0].name
  }
}
