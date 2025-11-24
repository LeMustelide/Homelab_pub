provider "kubernetes" {
  # Configuration pour se connecter à votre cluster Kubernetes
  # Par exemple, vous pouvez spécifier le fichier de configuration avec config_path
  config_path = "./kubeconfig.yaml"
}

resource "kubernetes_namespace" "minecraft-miagenda" {
  metadata {
    name = "minecraft-miagenda-namespace"
  }
}

resource "kubernetes_deployment" "minecraft_server" {
  metadata {
    name      = "minecraft-server"
    namespace = kubernetes_namespace.minecraft-miagenda.metadata[0].name
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "minecraft"
      }
    }

    template {
      metadata {
        labels = {
          app = "minecraft"
        }
      }

      spec {
        container {
          image = "itzg/minecraft-server"
          name  = "minecraft"

          resources {
            limits = {
              cpu    = "3000m"
              memory = "6144Mi"
            }
            requests = {
              cpu    = "1500m"
              memory = "4096Mi"
            }
          }

          env {
            name  = "EULA"
            value = "TRUE"
          }

          env {
            name  = "VERSION"
            value = "1.20.4"
          }

          env {
            name  = "MEMORY"
            value = "4G"
          }

          volume_mount {
            mount_path = "/data" # Le chemin dans le conteneur où le volume sera monté
            name       = "minecraft-storage"
          }

          # volume_mount {
          #   mount_path = "/data/"  # Chemin de montage dans le conteneur
          #   name       = "config"
          #   read_only  = true
          # }
        }

        volume {
          name = "minecraft-storage"

          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.minecraft_pvc.metadata[0].name
          }
        }

        volume {
          name = "config"

          config_map {
            name = "minecraft-config"  # Nom de votre ConfigMap
          }
        }

        affinity {
          node_affinity {
            required_during_scheduling_ignored_during_execution {
              node_selector_term {
                match_expressions {
                  key      = "kubernetes.io/hostname"
                  operator = "In"
                  values   = ["nip-02"]
                }
              }
            }
          }
        }

      }
    }
  }
}

resource "kubernetes_service" "minecraft_service" {
  metadata {
    name      = "minecraft-service"
    namespace = kubernetes_namespace.minecraft-miagenda.metadata[0].name
  }

  spec {
    selector = {
      app = "minecraft"
    }

    port {
      node_port   = 30000
      port        = 25565
      target_port = 25565
    }

    type = "NodePort"
  }
}

resource "kubernetes_persistent_volume" "minecraft_pv" {
  metadata {
    name = "minecraft-pv"
  }
  spec {
    capacity = {
      storage = "10Gi" # Taille du volume
    }
    access_modes = ["ReadWriteMany"] # Mode d'accès
    persistent_volume_source {
      host_path {
        path = "/mnt/data/minecraft" # Chemin sur le nœud hôte
      }
    }
  }
}

resource "kubernetes_persistent_volume_claim" "minecraft_pvc" {
  metadata {
    name      = "minecraft-pvc"
    namespace = kubernetes_namespace.minecraft-miagenda.metadata[0].name
  }
  spec {
    access_modes = ["ReadWriteMany"]
    resources {
      requests = {
        storage = "10Gi"
      }
    }
  }
}
