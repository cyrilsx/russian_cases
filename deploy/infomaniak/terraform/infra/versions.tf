terraform {
  required_version = ">= 1.6"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

# Authentication — two options, no clouds.yaml needed for the first one:
#   1. Environment variables from the Infomaniak "OpenStack RC file":
#        source openrc.sh   # sets OS_AUTH_URL, OS_PROJECT_NAME, OS_USERNAME, OS_PASSWORD...
#      (leave cloud_name empty — the provider then reads OS_* directly; do NOT set OS_CLOUD)
#   2. ~/.config/openstack/clouds.yaml entry named e.g. "infomaniak":
#        cloud_name = "infomaniak"   in terraform.tfvars
provider "openstack" {
  cloud = var.cloud_name == "" ? null : var.cloud_name
}
