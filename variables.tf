variable "compartment_ocid" {
  description = "OCID do compartment"
  type        = string
}

variable "tenancy_ocid" {
  description = "OCID da tenancy"
  type        = string
}

variable "user_ocid" {
  description = "OCID do usuário"
  type        = string
}

variable "fingerprint" {
  description = "Fingerprint da chave API"
  type        = string
}

variable "private_key_path" {
  description = "Caminho para a chave privada"
  type        = string
}

variable "region" {
  description = "Região da OCI"
  type        = string
}

variable "db_admin_password" {
  description = "Senha do admin do banco de dados"
  type        = string
  sensitive   = true
}

variable "arm_image_ocid" {
  description = "OCID da imagem Oracle Linux para arquitetura ARM (aarch64)."
  type        = string
}

variable "instance_definitions" {
  description = "Um mapa de objetos que definem as VMs a serem criadas."
  type = map(object({
    shape           = string
    ocpus           = number
    memory_in_gbs   = number
    boot_volume_id  = optional(string, null)
  }))
  default = {}
}