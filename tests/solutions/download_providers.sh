cat > main.tf <<'E'
terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "2.9.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}
E
terraform init
