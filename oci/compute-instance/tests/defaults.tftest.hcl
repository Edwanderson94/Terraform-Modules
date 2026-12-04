mock_provider "oci" {}

run "secure_defaults" {
  command = plan

  variables {
    compartment_id = "ocid1.compartment.oc1..example"
    instances = {
      test = {
        display_name        = "test-instance"
        availability_domain = "AD-1"
        shape               = "VM.Standard.A1.Flex"
        image_id            = "ocid1.image.oc1..example"
        subnet_id           = "ocid1.subnet.oc1..example"
      }
    }
  }

  assert {
    condition     = oci_core_instance.this["test"].create_vnic_details[0].assign_public_ip == "false"
    error_message = "O default precisa desabilitar IP público."
  }

  assert {
    condition     = oci_core_instance.this["test"].preserve_boot_volume == true
    error_message = "O default precisa preservar o boot volume."
  }
}
