# database.tf
resource "oci_database_autonomous_database" "cdkteck_adb" {
  
  compartment_id           = var.compartment_ocid
  db_name                  = "CDKTECKDB"
  display_name             = "ADB-CDKTECK-PRO"

  admin_password           = var.db_admin_password
  db_workload         = "OLTP"
  is_free_tier        = true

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