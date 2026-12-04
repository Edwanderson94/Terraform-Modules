variable "compartment_id" {
  description = "OCID do compartment OCI que receberá as instâncias."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.compartment_id) != ""
    error_message = "compartment_id não pode ser vazio."
  }
}

variable "instances" {
  description = "Instâncias a criar, indexadas por uma chave estável. A subnet existente é obrigatória por instância."
  type = map(object({
    display_name            = string
    availability_domain     = string
    shape                   = string
    image_id                = string
    subnet_id               = string
    hostname_label          = optional(string)
    assign_public_ip        = optional(bool, false)
    private_ip              = optional(string)
    nsg_ids                 = optional(set(string), [])
    boot_volume_size_in_gbs = optional(number)
    boot_volume_vpus_per_gb = optional(number)
    shape_config = optional(object({
      ocpus         = number
      memory_in_gbs = number
    }))
    ssh_authorized_keys = optional(string)
  }))
  nullable = false

  validation {
    condition = length(var.instances) > 0 && alltrue([
      for name, instance in var.instances :
      trimspace(name) != "" &&
      trimspace(instance.display_name) != "" &&
      trimspace(instance.availability_domain) != "" &&
      trimspace(instance.shape) != "" &&
      trimspace(instance.image_id) != "" &&
      trimspace(instance.subnet_id) != ""
    ])
    error_message = "Informe ao menos uma instância e preencha nome, AD, shape, imagem e subnet em cada entrada."
  }

  validation {
    condition = alltrue([
      for instance in values(var.instances) :
      instance.boot_volume_size_in_gbs == null || instance.boot_volume_size_in_gbs >= 50
    ])
    error_message = "boot_volume_size_in_gbs deve ser pelo menos 50 GB quando informado."
  }

  validation {
    condition = alltrue([
      for instance in values(var.instances) :
      instance.boot_volume_vpus_per_gb == null || contains([0, 10, 20, 30, 40, 50], instance.boot_volume_vpus_per_gb)
    ])
    error_message = "boot_volume_vpus_per_gb deve ser um nível OCI suportado: 0, 10, 20, 30, 40 ou 50."
  }
}

variable "cloud_init_by_instance" {
  description = "Conteúdo cloud-init em texto claro, indexado pelas chaves de instances e enviado codificado à OCI. Não inclua segredos persistentes."
  type        = map(string)
  default     = {}
  nullable    = false
  sensitive   = true

  validation {
    condition = alltrue([
      for name in nonsensitive(keys(var.cloud_init_by_instance)) : contains(keys(var.instances), name)
    ])
    error_message = "Cada chave de cloud_init_by_instance precisa corresponder a uma chave de instances."
  }
}

variable "preserve_boot_volume" {
  description = "Preserva o boot volume ao destruir/substituir a instância. Volumes preservados permanecem cobrados e devem ser geridos separadamente."
  type        = bool
  default     = true
  nullable    = false
}

variable "freeform_tags" {
  description = "Freeform tags aplicadas a todas as instâncias para ambiente, serviço, responsável e centro de custo."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "defined_tags" {
  description = "Defined tags OCI aplicadas a todas as instâncias. Os namespaces precisam existir no tenancy."
  type        = map(string)
  default     = {}
  nullable    = false
}
