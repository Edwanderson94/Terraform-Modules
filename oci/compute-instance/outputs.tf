output "instances" {
  description = "Dados úteis das instâncias criadas, indexados pelas mesmas chaves de entrada."
  value = {
    for name, instance in oci_core_instance.this : name => {
      id                  = instance.id
      display_name        = instance.display_name
      availability_domain = instance.availability_domain
      private_ip          = instance.private_ip
      public_ip           = instance.public_ip
      subnet_id           = instance.create_vnic_details[0].subnet_id
      state               = instance.state
    }
  }
}
