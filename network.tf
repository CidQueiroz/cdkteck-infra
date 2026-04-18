# Recurso para a VCN (Virtual Cloud Network)
# A VCN será criada no compartimento raiz (tenancy)
resource "oci_core_vcn" "cdkteck_vcn" {
  compartment_id = var.compartment_ocid
  display_name   = "VCN-CDKTECK"
  cidr_block     = "10.0.0.0/16"
  dns_label      = "cdkteckvcn"

  freeform_tags = {
    "Projeto" = "CDKTECK"
  }
}

# Internet Gateway para a VCN
resource "oci_core_internet_gateway" "ig" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "InternetGateway"
}

# Rota para o Internet Gateway
resource "oci_core_route_table" "route_table" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "RouteTable"
  
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.ig.id
  }
}

# Security List para permitir SSH e HTTP
resource "oci_core_security_list" "public_security_list" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "Public_Security_List"

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
  
  ingress_security_rules {
    protocol  = "6" # TCP
    source    = "0.0.0.0/0"
    stateless = false
    tcp_options {
      min = 80
      max = 80
    }
  }

  # Regra de acesso SSH
  ingress_security_rules {
    protocol  = "6" # TCP
    source    = "0.0.0.0/0"
    stateless = false
    tcp_options {
      min = 22
      max = 22
    }
  }
}

# Subnet pública para as VMs
resource "oci_core_subnet" "public_subnet" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.cdkteck_vcn.id
  display_name               = "PublicSubnet"
  cidr_block                 = "10.0.1.0/24"
  dns_label                  = "public"
  prohibit_public_ip_on_vnic = false
  route_table_id             = oci_core_route_table.route_table.id
  security_list_ids          = [oci_core_security_list.public_security_list.id]
}

data "oci_core_public_ip" "backend_reserved_ip" {
  id = "ocid1.publicip.oc1.sa-saopaulo-1.amaaaaaat34a2bqadcrcypgb6owz4rbqbo7xaph727zdahputuk74pkpxqjq "
  }

data "oci_core_public_ip" "staging_reserved_ip" {
  id = "ocid1.publicip.oc1.sa-saopaulo-1.amaaaaaat34a2bqaehjnyotlpnj3aox7jgssbdsl2xkiz4lvn7ivfyojq3xq"
  }

# --- Private Subnet for Data Science ---

# NAT Gateway para permitir acesso de saída à internet da subnet privada
resource "oci_core_nat_gateway" "nat_gateway" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "NAT-Gateway"
}

# Rota para o NAT Gateway
resource "oci_core_route_table" "private_route_table" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "PrivateRouteTable"
  
  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_nat_gateway.nat_gateway.id
  }
}

# Security List para a subnet privada
resource "oci_core_security_list" "private_security_list" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "Private_Security_List"

  # Permite todo o tráfego de saída
  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  # Permite tráfego de entrada da sub-rede pública (ex: para SSH a partir de um bastion)
  ingress_security_rules {
    protocol  = "6" # TCP
    source    = "10.0.1.0/24" # CIDR da sub-rede pública
    stateless = false
  }
}

# Subnet privada para o Data Science
resource "oci_core_subnet" "private_subnet" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.cdkteck_vcn.id
  display_name               = "PrivateSubnet"
  cidr_block                 = "10.0.2.0/24"
  dns_label                  = "private"
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private_route_table.id
  security_list_ids          = [oci_core_security_list.private_security_list.id]
}