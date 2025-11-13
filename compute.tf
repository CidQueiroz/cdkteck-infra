# Recurso dinâmico para criar múltiplas VMs com base no mapa de variáveis
resource "oci_core_instance" "instances" {
  for_each = var.instance_definitions

  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_ocid
  display_name        = each.key
  shape               = each.value.shape

  shape_config {
    ocpus         = each.value.ocpus
    memory_in_gbs = each.value.memory_in_gbs
  }

  create_vnic_details {
    subnet_id                 = oci_core_subnet.public_subnet.id
    assign_public_ip          = false
    assign_private_dns_record = true
    hostname_label            = each.key
  }

  source_details {
    # Se boot_volume_id estiver definido, usa o volume existente
    # Caso contrário, cria a partir da imagem
    source_type = lookup(each.value, "boot_volume_id", null) != null ? "bootVolume" : "image"
    source_id   = lookup(each.value, "boot_volume_id", null) != null ? each.value.boot_volume_id : var.arm_image_ocid
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
  }
}

# Data source para listar VNICs attachments da vm-bke-api
data "oci_core_vnic_attachments" "backend_vnic_attachments" {
  count               = contains(keys(var.instance_definitions), "vm-bke-api") ? 1 : 0
  compartment_id      = var.compartment_ocid
  instance_id         = oci_core_instance.instances["vm-bke-api"].id
}

# Data source para obter detalhes da VNIC primária da vm-bke-api
data "oci_core_vnic" "backend_vnic" {
  count   = contains(keys(var.instance_definitions), "vm-bke-api") ? 1 : 0
  vnic_id = data.oci_core_vnic_attachments.backend_vnic_attachments[0].vnic_attachments[0].vnic_id
}

# Data source para obter o private IP ID da VNIC do backend
data "oci_core_private_ips" "backend_private_ips" {
  count   = contains(keys(var.instance_definitions), "vm-bke-api") ? 1 : 0
  vnic_id = data.oci_core_vnic.backend_vnic[0].id
}

# Gerencia o IP público reservado existente para backend
resource "oci_core_public_ip" "backend_reserved_ip" {
  compartment_id = var.compartment_ocid
  lifetime       = "RESERVED"
  display_name   = "ip-vm-backend"
  
  # Associa ao private IP primário da vm-bke-api quando ela existir
  private_ip_id = try(
    data.oci_core_private_ips.backend_private_ips[0].private_ips[0].id,
    null
  )
  
  lifecycle {
    # Previne que o Terraform destrua o IP reservado
    prevent_destroy = true
    ignore_changes  = [defined_tags, freeform_tags]
  }
}

# ============================================================
# STAGING
# ============================================================

# Data source para listar VNICs attachments da vm-staging
data "oci_core_vnic_attachments" "staging_vnic_attachments" {
  count               = contains(keys(var.instance_definitions), "vm-staging") ? 1 : 0
  compartment_id      = var.compartment_ocid
  instance_id         = oci_core_instance.instances["vm-staging"].id
}

# Data source para obter detalhes da VNIC primária da vm-staging
data "oci_core_vnic" "staging_vnic" {
  count   = contains(keys(var.instance_definitions), "vm-staging") ? 1 : 0
  vnic_id = data.oci_core_vnic_attachments.staging_vnic_attachments[0].vnic_attachments[0].vnic_id
}

# Data source para obter o private IP ID da VNIC do staging
data "oci_core_private_ips" "staging_private_ips" {
  count   = contains(keys(var.instance_definitions), "vm-staging") ? 1 : 0
  vnic_id = data.oci_core_vnic.staging_vnic[0].id
}

# Gerencia o IP público reservado existente para staging
resource "oci_core_public_ip" "staging_reserved_ip" {
  compartment_id = var.compartment_ocid
  lifetime       = "RESERVED"
  display_name   = "ip-vm-staging"
  
  # Associa ao private IP primário da vm-staging quando ela existir
  private_ip_id = try(
    data.oci_core_private_ips.staging_private_ips[0].private_ips[0].id,
    null
  )
  
  lifecycle {
    # Previne que o Terraform destrua o IP reservado
    prevent_destroy = true
    ignore_changes  = [defined_tags, freeform_tags]
  }
}