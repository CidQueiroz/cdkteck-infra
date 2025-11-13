/*
# Arquivo: load_balancer.tf (Sintaxe Corrigida)

# Recurso temporário para quebrar a dependência no apply. Será removido depois.
resource "oci_load_balancer_backend_set" "cdkteck_backend_set" {
  name             = "BS-CDKTECK"
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  policy           = "ROUND_ROBIN"
  health_checker {
    protocol = "HTTP"
    port     = 80
    url_path = "/"
  }
}

# O recurso principal do Load Balancer
resource "oci_load_balancer_load_balancer" "cdkteck_lb" {
  compartment_id = var.compartment_ocid
  display_name   = "LB-CDKTECK-PRO"
  shape          = "flexible"

  shape_details {
    minimum_bandwidth_in_mbps = 10
    maximum_bandwidth_in_mbps = 100
  }

  subnet_ids = [
    oci_core_subnet.public_subnet.id
  ]
}

# --- Backend Sets Específicos por Aplicação ---

resource "oci_load_balancer_backend_set" "bs_api" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "BS-API"
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol = "HTTP"
    port     = 8000
    url_path = "/health"
  }
}

resource "oci_load_balancer_backend" "backend_api" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  backendset_name  = oci_load_balancer_backend_set.bs_api.name
  ip_address       = oci_core_instance.instances["vm-backend-api"].private_ip
  port             = 8000
}

resource "oci_load_balancer_backend_set" "bs_hub" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "BS-HUB"
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol = "HTTP"
    port     = 3000
    url_path = "/"
  }
}

resource "oci_load_balancer_backend" "backend_hub" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  backendset_name  = oci_load_balancer_backend_set.bs_hub.name
  ip_address       = oci_core_instance.instances["vm-frontend-hub"].private_ip
  port             = 3000
}

resource "oci_load_balancer_backend_set" "bs_apps" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "BS-APPS"
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol = "HTTP"
    port     = 3001
    url_path = "/"
  }
}

resource "oci_load_balancer_backend" "backend_apps" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  backendset_name  = oci_load_balancer_backend_set.bs_apps.name
  ip_address       = oci_core_instance.instances["vm-frontend-apps"].private_ip
  port             = 3001
}

# --- Lógica de Roteamento de Camada 7 (SINTAXE CORRIGIDA) ---

resource "oci_load_balancer_path_route_set" "prs_main" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "PRS-Main"

  # Regra para a API
  path_routes {
    path             = "/api"
    backend_set_name = oci_load_balancer_backend_set.bs_api.name
    path_match_type {
      match_type = "PREFIX_MATCH"
    }
  }

  # Regra para o GestaoRPD
  path_routes {
    path             = "/gestaorpd"
    backend_set_name = oci_load_balancer_backend_set.bs_apps.name
    path_match_type {
      match_type = "PREFIX_MATCH"
    }
  }
}

# --- Listener ---

resource "oci_load_balancer_listener" "cdkteck_http_listener" {
  load_balancer_id         = oci_load_balancer_load_balancer.cdkteck_lb.id
  name                     = "HTTP-Listener"
  port                     = 80
  protocol                 = "HTTP"
  
  default_backend_set_name = oci_load_balancer_backend_set.bs_hub.name
  
  path_route_set_name      = oci_load_balancer_path_route_set.prs_main.name
}
*/
