# Rag Lab's cloud pieces, apart from any other project: its own state, its own resource group. It only refers to the
# shared container registry by name; the registry itself is declared elsewhere. Apply with `terraform apply` from here,
# signed in with `az login`, and GITHUB_TOKEN (admin on this repo) in the shell.
terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.12" }
    github  = { source = "integrations/github", version = "~> 6.6" }
  }

  backend "azurerm" {
    resource_group_name  = "tfstate"
    storage_account_name = "tdfterraformstate"
    container_name       = "tfstate"
    key                  = "rag-lab.tfstate"
    use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
}

provider "github" {
  owner = "MinoThauros"
}
