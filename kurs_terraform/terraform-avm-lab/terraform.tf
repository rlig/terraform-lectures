terraform {
  required_version = "~> 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0" # Sticking to v3 for broad compatibility
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  # CRITICAL for students: Prevents "403 Forbidden" on provider registration
  subscription_id            = "a5036fe4-1503-4cf2-9e46-af6427292bf8"
  skip_provider_registration = true
}
