# Configuración del proveedor AWS
# Usa la variable "region" definida en variables.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region

  # Tags por defecto para identificar recursos del proyecto
  default_tags {
    tags = {
      Project = var.project_name
    }
  }
}
