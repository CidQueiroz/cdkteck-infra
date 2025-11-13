terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 5.46.0"
    }
  }
}

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

# Variável para o OCID do tenancy (raiz)
# O OCID do tenancy precisa ser fornecido pelo usuário.
# Você pode encontrá-lo no console da OCI em Governança e Administração > Detalhes do Tenancy.
# variable "tenancy_ocid" {
#   description = "O OCID do tenancy (compartimento raiz)."
#   type        = string
#   default     = "ocid1.tenancy.oc1..aaaaaaaaepnjwieccomc5clfl5rw56tinehlx3fmpfnm5avoisd63z2q5ffq" }

#variable "db_admin_password" {
#  description = "A senha do administrador do Autonomous Database."
#  type        = string
#  sensitive   = true }

# Data Source para obter todos os ADs em Ashburn. Essencial para o código!
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Output para os IPs públicos das VMs
output "backend_public_ip" {
  description = "IP público do Backend (API Django)"
  value       = oci_core_instance.instances["vm-bke-api"].public_ip
}

/*
output "frontend_hub_public_ip" {
  description = "IP público do FrontendHub (cdkteck.com.br)"
  value       = oci_core_instance.instances["vm-frontend-hub"].public_ip
}

output "frontend_apps_public_ip" {
  description = "IP público dos Frontends Apps (Caça-Preço, GestãoRPD, SenseiDB)"
  value       = oci_core_instance.instances["vm-frontend-apps"].public_ip
}
*/

variable "ssh_public_key" {
  description = "Conteúdo da chave pública SSH para as VMs."
  type        = string
  # Sugestão: Use o conteúdo real da sua chave pública aqui, se não for sensível
  # Caso contrário, passe via CLI ou tfvars.
}