# database.tf
resource "oci_database_autonomous_database" "cdkteck_adb" {
  
  compartment_id           = var.compartment_ocid
  db_name                  = "CDKTECKDB"
  display_name             = "ADB-CDKTECK-PRO"

  admin_password           = var.db_admin_password
  db_workload         = "OLTP" # MUDANÇA CRÍTICA
  is_free_tier        = false  # MUDANÇA CRÍTICA
  compute_model            = "ECPU"
  compute_count            = 2
  data_storage_size_in_tbs = 1
  is_auto_scaling_enabled  = true

  freeform_tags = {
    "Projeto"  = "CDKTECK"
    "Ambiente" = "Producao"
  }

  lifecycle {
    ignore_changes = [
      admin_password
    ]
  }
}