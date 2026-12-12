# Deploys the Chainlit workshop UI directly (pre-built public image, no
# build/push step) rather than via modules/ui/k8s.yaml — see the NOTE in that
# file. Fronts whichever per-lab agent Services are up via agents_registry.py.
resource "kubernetes_deployment" "chatui" {
  metadata {
    name      = "chainlit-ui"
    namespace = "default"
    labels    = { app = "chainlit-ui" }
  }

  spec {
    replicas = 1

    selector {
      match_labels = { app = "chainlit-ui" }
    }

    template {
      metadata {
        labels = { app = "chainlit-ui" }
      }

      spec {
        container {
          name  = "chainlit-ui"
          image = "public.ecr.aws/e9a3v2u0/chainlit-ui:latest"

          port {
            container_port = 8000
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "chatui" {
  metadata {
    name      = "chainlit-ui"
    namespace = "default"
  }

  spec {
    selector = { app = "chainlit-ui" }

    port {
      port        = 80
      target_port = 8000
    }
  }
}

resource "kubernetes_ingress_v1" "chatui" {
  metadata {
    name      = "chainlit-ui"
    namespace = "default"
    annotations = {
      "alb.ingress.kubernetes.io/scheme"         = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"    = "ip"
      # Open by default so the workshop UI is reachable out of the box.
      # Narrow this to your own CIDR before leaving the cluster up unattended.
      "alb.ingress.kubernetes.io/inbound-cidrs"  = "0.0.0.0/0"
    }
  }

  spec {
    ingress_class_name = "alb"

    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = kubernetes_service.chatui.metadata[0].name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [module.eks_blueprints_addons]
}
