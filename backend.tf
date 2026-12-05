# ==============================================================================
# Backend remoto (IL2.3)
# El estado de CineAndes Stream queda en el bucket creado para el examen, con
# cifrado y versionado. El bloqueo de estado usa el archivo .tflock de S3
# (use_lockfile), disponible desde Terraform 1.10.
#
# Para migrar el estado local que ya existía se ejecutó:
#   terraform init -migrate-state
# ==============================================================================

terraform {
  backend "s3" {
    bucket       = "tfstate-cineandes-stream-mp"
    key          = "cineandes-stream/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
