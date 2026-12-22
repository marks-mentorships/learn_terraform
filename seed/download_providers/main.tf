# Exercise: Download the providers
#
# 1. In this file, add two more providers next to `local` and `random`:
#      docker   source "kreuzwerker/docker"   version "4.7.0"
#      aws      source "hashicorp/aws"        version "6.75.0"
# 2. In your second terminal tab:
#      source ~/learn_terraform/env.sh
#      cd ~/learn_terraform/playground/download_providers
#      terraform init
#    This downloads about 200 MB, once. Later exercises reuse the files.
# 3. terraform fmt           It lines up the spaces in this file. The check asks for it.
# 4. In the course tab, type v and press Enter.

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
    # TODO: docker
    # TODO: aws
  }
}
