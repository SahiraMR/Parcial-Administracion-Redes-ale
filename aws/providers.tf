provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = "Parcial-Redes"
      ManagedBy = "Terraform"
      Cloud     = "AWS"
    }
  }
}
