# Define specific Terraform and provider requirements for this module
terraform {
  # Ensure the user is using a modern version of Terraform
  required_version = ">= 1.0"

  # List the external providers this module depends on
  required_providers {
    # Specifically requires the HashiCorp AWS provider
    aws = {
      source  = "hashicorp/aws"
      # Version pinning to ensure compatibility
      version = ">= 4.0"
    }
  }
}
