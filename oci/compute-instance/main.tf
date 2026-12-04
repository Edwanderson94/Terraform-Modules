resource "oci_core_instance" "this" {
  for_each = var.instances

  compartment_id       = var.compartment_id
  availability_domain  = each.value.availability_domain
  display_name         = each.value.display_name
  shape                = each.value.shape
  preserve_boot_volume = var.preserve_boot_volume
  freeform_tags        = var.freeform_tags
  defined_tags         = var.defined_tags

  source_details {
    source_type             = "image"
    source_id               = each.value.image_id
    boot_volume_size_in_gbs = each.value.boot_volume_size_in_gbs
    boot_volume_vpus_per_gb = each.value.boot_volume_vpus_per_gb
  }

  create_vnic_details {
    subnet_id        = each.value.subnet_id
    assign_public_ip = each.value.assign_public_ip
    hostname_label   = each.value.hostname_label
    private_ip       = each.value.private_ip
    nsg_ids          = each.value.nsg_ids
  }

  dynamic "shape_config" {
    for_each = each.value.shape_config == null ? [] : [each.value.shape_config]

    content {
      ocpus         = shape_config.value.ocpus
      memory_in_gbs = shape_config.value.memory_in_gbs
    }
  }

  metadata = merge(
    each.value.ssh_authorized_keys == null ? {} : {
      ssh_authorized_keys = each.value.ssh_authorized_keys
    },
    contains(nonsensitive(keys(var.cloud_init_by_instance)), each.key) ? {
      user_data = base64encode(var.cloud_init_by_instance[each.key])
    } : {}
  )
}
