resource "oci_core_security_list" "data_science_security_list" {
  compartment_id = var.compartment_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "DataScience_Security_List"

  # Permite todo tráfego de saída (necessário para NAT)
  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  # Permite SSH da subnet pública (para acesso via bastion)
  ingress_security_rules {
    protocol  = "6" # TCP
    source    = "10.0.1.0/24"
    tcp_options {
      min = 22
      max = 22
    }
  }

  # Permite tráfego interno na VCN (necessário para serviços OCI)
  ingress_security_rules {
    protocol  = "all"
    source    = "10.0.0.0/16"
  }

  # Permite tráfego HTTPS (necessário para notebook sessions)
  ingress_security_rules {
    protocol  = "6" # TCP
    source    = "0.0.0.0/0"
    tcp_options {
      min = 443
      max = 443
    }
  }
}
