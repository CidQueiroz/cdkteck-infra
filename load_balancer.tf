# The main Load Balancer resource
resource "oci_load_balancer_load_balancer" "cdkteck_lb" {
  compartment_id = var.compartment_ocid
  display_name   = "LB-CDKTECK-PRO"
  shape          = "10Mbps"

  subnet_ids = [
    oci_core_subnet.public_subnet.id
  ]
}

# --- Backend Sets for Production and Staging APIs ---

# Backend Set for the Production API (vm-bke-api)
resource "oci_load_balancer_backend_set" "bs_backend_api" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "BS-BACKEND-API" # Renamed as requested
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol = "HTTP"
    port     = 8000
    url_path = "/health" # Assumes a common health check endpoint
  }
}

resource "oci_load_balancer_backend" "backend_api_prod" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  backendset_name  = oci_load_balancer_backend_set.bs_backend_api.name
  ip_address       = oci_core_instance.instances["vm-bke-api"].private_ip
  port             = 8000
}

# Backend Set for the Staging API (vm-staging)
resource "oci_load_balancer_backend_set" "bs_staging" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "BS-STAGING"
  policy           = "ROUND_ROBIN"

  health_checker {
    protocol = "HTTP"
    port     = 8000
    url_path = "/health" # Assumes a common health check endpoint
  }
}

resource "oci_load_balancer_backend" "backend_api_staging" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  backendset_name  = oci_load_balancer_backend_set.bs_staging.name
  ip_address       = oci_core_instance.instances["vm-staging"].private_ip
  port             = 8000
}

# --- Layer 7 Routing Logic for All Projects ---

resource "oci_load_balancer_path_route_set" "prs_main" {
  load_balancer_id = oci_load_balancer_load_balancer.cdkteck_lb.id
  name             = "PRS-Main"

  # --- Production API Routes ---
  path_routes {
    path             = "/cacapreco/api"
    backend_set_name = oci_load_balancer_backend_set.bs_backend_api.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }
  path_routes {
    path             = "/gestaorpd/api"
    backend_set_name = oci_load_balancer_backend_set.bs_backend_api.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }
  path_routes {
    path             = "/papodados/api"
    backend_set_name = oci_load_balancer_backend_set.bs_backend_api.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }

  # --- Staging API Routes ---
  path_routes {
    path             = "/staging/cacapreco/api"
    backend_set_name = oci_load_balancer_backend_set.bs_staging.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }
  path_routes {
    path             = "/staging/gestaorpd/api"
    backend_set_name = oci_load_balancer_backend_set.bs_staging.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }
  path_routes {
    path             = "/staging/papodados/api"
    backend_set_name = oci_load_balancer_backend_set.bs_staging.name
    path_match_type { match_type = "PREFIX_MATCH" }
  }
}

# --- Listener ---

resource "oci_load_balancer_listener" "cdkteck_http_listener" {
  load_balancer_id         = oci_load_balancer_load_balancer.cdkteck_lb.id
  name                     = "HTTP-Listener"
  port                     = 80
  protocol                 = "HTTP"
  default_backend_set_name = oci_load_balancer_backend_set.bs_backend_api.name
  path_route_set_name      = oci_load_balancer_path_route_set.prs_main.name
}

output "load_balancer_public_ip" {
  description = "The public IP address of the OCI Load Balancer."
  value       = [for ip_detail in oci_load_balancer_load_balancer.cdkteck_lb.ip_address_details : ip_detail.ip_address if ip_detail.is_public][0]
}