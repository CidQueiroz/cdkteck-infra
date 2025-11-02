terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }
}

# O Terraform usará o arquivo de configuração padrão (mnt\c\Users\cydyq\Documents\Python\CDKTECK\docs-gerais\Key\config)
provider "oci" {
  # O ideal é configurar as variáveis de ambiente OCI_REGION, OCI_TENANCY_OCID, OCI_USER_OCID, OCI_FINGERPRINT, OCI_PRIVATE_KEY_PATH
  # ou usar um arquivo de configuração OCI.
  # Para este exemplo, vamos usar a região diretamente.
  region = "us-ashburn-1" # Região de Alta Disponibilidade escolhida
}

# Variável para o OCID do tenancy (raiz)
# O OCID do tenancy precisa ser fornecido pelo usuário.
# Você pode encontrá-lo no console da OCI em Governança e Administração > Detalhes do Tenancy.
variable "tenancy_ocid" {
  description = "O OCID do tenancy (compartimento raiz)."
  type        = string
  default     = "ocid1.tenancy.oc1..aaaaaaaaepnjwieccomc5clfl5rw56tinehlx3fmpfnm5avoisd63z2q5ffq"
}

variable "db_admin_password" {
  description = "A senha do administrador do Autonomous Database."
  type        = string
  sensitive   = true
}

# Recurso para a VCN (Virtual Cloud Network)
# A VCN será criada no compartimento raiz (tenancy)
resource "oci_core_vcn" "cdkteck_vcn" {
  compartment_id = var.tenancy_ocid
  display_name   = "VCN-CDKTECK"
  cidr_block     = "10.0.0.0/16"
  dns_label      = "cdkteckvcn"

  freeform_tags = {
    "Projeto" = "CDKTECK"
  }
}

# Data Source para obter todos os ADs em Ashburn. Essencial para o código!
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Internet Gateway para a VCN
resource "oci_core_internet_gateway" "ig" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "InternetGateway"
}

# Rota para o Internet Gateway
resource "oci_core_route_table" "route_table" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "RouteTable"

  route_rules {
    destination       = "0.0.0.0/0"
    network_entity_id = oci_core_internet_gateway.ig.id
  }
}

# Security List para permitir SSH
resource "oci_core_security_list" "ssh_security_list" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "SSH_Security_List"

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }

  ingress_security_rules {
    protocol    = "6" # TCP
    source      = "0.0.0.0/0"
    stateless   = false
    tcp_options {
      min = 22
      max = 22
    }
  }
}

# Subnet pública para a VM
resource "oci_core_subnet" "public_subnet" {
  compartment_id = var.tenancy_ocid
  vcn_id         = oci_core_vcn.cdkteck_vcn.id
  display_name   = "PublicSubnet"
  cidr_block     = "10.0.1.0/24"
  dns_label      = "public"
  prohibit_public_ip_on_vnic = false
  route_table_id = oci_core_route_table.route_table.id
  security_list_ids = [oci_core_security_list.ssh_security_list.id]
}

# VM principal para as aplicações CDKTECK (ARM-based)
resource "oci_core_instance" "cdkteck_vm" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.tenancy_ocid
  display_name        = "vm_cdkteck"
  shape               = "VM.Standard.A1.Flex"

  shape_config {
    ocpus = 1
    memory_in_gbs = 6
  }

  create_vnic_details {
    subnet_id        = oci_core_subnet.public_subnet.id
    assign_public_ip = true
  }

  source_details {
    source_type = "image"
    source_id   = "ocid1.image.oc1.iad.aaaaaaaaoxcb6yp3brpepe726ar3bsadhbs3mqrn6cyaeq2dneo75opgfija"
  }

  metadata = {
    ssh_authorized_keys = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCoz1crKmidO4Nelcgr/BtFYji5GV2VPQ9X6t6H7rJ09czrGtQ94U0TdSfd4Itg6MM9q48P3ozTfbC69e4xFSeh4VWESDmnmVjLhMCCAUChSB6HXFS90r5DTUvvHZKXY9NE9hS13LnIpkSFhxGpTXD5eqn+fj4HD6BP11bEEniM/E898kRsoWhEBbdPrJB+UahldlYggDgzb+CKaLg+Uu0IWXocLqCN2cXUkYsCoyQoKZDPFf28x4Q/9qN8D+UfY7mrnvM8/KsZ3bFHdSwFTwwAwfKWdxIdzptKTk5qb+03bqNicnJVvFiMkoVzxNUI2TuRpXzXj5gPDyPHiIwmp1OPxsNvYju9f1n6FimSI0M9XLE5LjHPS4Ja/ojlMDS2tLHXOx2aJlgJMCv00MO/DDmiRuBW63rzfqaec9UnOby2q3UR+JkqqgkTx+N1eymQ9CnwrV+MdpVpXv947svqmJRSIcLOnSBrHuDnmrXDNcitWCF6DH/UkekSFFqr3GndCWTMS9/4h6qSx1uz8amI9j19tWGtSU6RYPH9A1arer/7zcAkKhJqFBkhEKUViif4cAtP7F17rQ2OTkqVXUZYTLcoy6qh5DKc3vNkop+hhIZb3t2gmFVsaxISxqL7/BKCEcUsve5RvDv2UFaOX11J+A2/J/atQz+Lfw0h3/tlonEKPw== cidquei@NoteCydyQueiroz"
  }

  freeform_tags = {
    "Projeto" = "CDKTECK"
  }
}

# Autonomous Database para o Caça-Preço
resource "oci_database_autonomous_database" "cdkteck_adb" {
  compartment_id      = var.tenancy_ocid
  db_name             = "CDKTECKDB"
  display_name        = "ADB-CDKTECK"
  admin_password      = var.db_admin_password
  db_workload         = "DW" # Data Warehouse
  is_free_tier        = true

  freeform_tags = {
    "Projeto" = "CDKTECK"
  }
}

# Output para o IP público da VM
output "vm_public_ip" {
  description = "O endereço IP público da instância da VM."
  value       = oci_core_instance.cdkteck_vm.public_ip
}