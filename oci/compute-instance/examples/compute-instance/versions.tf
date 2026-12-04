terraform {
  required_version = ">= 1.3, < 2.0"

  backend "oci" {}

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 8.0"
    }
  }
}
