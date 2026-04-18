resource "oci_core_subnet" "datascience_subnet" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = oci_core_vcn.cdkteck_vcn.id
  display_name               = "DataScience_Subnet"
  cidr_block                 = "10.0.3.0/24"  # Nova faixa IP
  dns_label                  = "datascience"
  prohibit_public_ip_on_vnic = false  # ⭐ SUBNET PÚBLICA para Data Science
  route_table_id             = oci_core_route_table.route_table.id  # Usar route table pública
  security_list_ids          = [oci_core_security_list.public_security_list.id]  # Usar security list pública

  freeform_tags = {
    Purpose = "DataScience"
  }
}
