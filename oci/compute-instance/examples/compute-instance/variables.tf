variable "region" {
  description = "Região OCI do ambiente consumidor."
  type        = string
}

variable "compartment_id" {
  description = "OCID do compartment de desenvolvimento."
  type        = string
}

variable "availability_domain" {
  description = "Availability Domain da instância."
  type        = string
}

variable "image_id" {
  description = "OCID imutável da imagem compatível com o shape."
  type        = string
}

variable "subnet_id" {
  description = "OCID da subnet existente; prefira subnet privada."
  type        = string
}

variable "shape" {
  description = "Shape OCI compatível com imagem e shape_config."
  type        = string
}

variable "shape_config" {
  description = "OCpus e memória para shapes flexíveis; nulo para shapes fixos."
  type = object({
    ocpus         = number
    memory_in_gbs = number
  })
  default  = null
  nullable = true
}

variable "ssh_authorized_keys" {
  description = "Chaves públicas SSH autorizadas. Nunca forneça chave privada."
  type        = string
  default     = null
}

variable "cloud_init" {
  description = "Cloud-init opcional em texto claro, sem segredos duradouros."
  type        = string
  default     = null
  sensitive   = true
}
