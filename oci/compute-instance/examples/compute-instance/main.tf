provider "oci" {
  region = var.region
}

module "compute_instance" {
  source = "../../"

  compartment_id = var.compartment_id
  instances = {
    dev = {
      display_name        = "compute-instance-dev"
      availability_domain = var.availability_domain
      shape               = var.shape
      shape_config        = var.shape_config
      image_id            = var.image_id
      subnet_id           = var.subnet_id
      assign_public_ip    = false
      ssh_authorized_keys = var.ssh_authorized_keys
    }
  }
  cloud_init_by_instance = var.cloud_init == null ? {} : { dev = var.cloud_init }
  preserve_boot_volume   = true
  freeform_tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Service     = "compute-instance-example"
  }
}

output "instances" {
  description = "Identificadores, IPs privados e estado da instância de exemplo."
  value       = module.compute_instance.instances
}
