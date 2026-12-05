# ==============================================================================
# Locals
# Aquí se concentran las funciones internas: lower, format, merge, lookup,
# cidrsubnet y slice. Los recursos de main.tf consumen estos valores para no
# repetir cálculos ni textos.
# ==============================================================================

locals {
  # Nombre base de todos los recursos, siempre en minúsculas y con las
  # iniciales del estudiante.
  nombre_base = lower(format("%s-%s", var.project_name, var.student_initials))

  # Zonas de disponibilidad tomadas del data source, recortadas según la
  # cantidad pedida (slice).
  zonas = slice(data.aws_availability_zones.available.names, 0, var.cantidad_zonas)

  # Tipo de instancia: si instance_type viene informado se respeta; si no,
  # se busca por ambiente con lookup y un valor por defecto.
  tipo_instancia = var.instance_type != "" ? var.instance_type : lookup(var.tipos_instancia, var.ambiente, "t3.micro")

  # Etiquetas comunes, mezcladas con merge para agregar el centro de costo.
  etiquetas = merge(
    {
      Project     = var.project_name
      Environment = var.ambiente
      Owner       = var.student_initials
      ManagedBy   = "Terraform"
    },
    {
      CostCenter = format("cc-%s", var.student_initials)
    }
  )

  # CIDR de cada subred pública calculado con cidrsubnet a partir del bloque
  # de la VPC (10.60.0.0/16 -> 10.60.1.0/24, 10.60.2.0/24, ...).
  subredes_publicas = [for i in range(var.cantidad_zonas) : cidrsubnet(var.vpc_cidr, 8, i + 1)]

  # Nombre del bucket: minúsculas, con guiones y sin guiones bajos, que S3 no
  # acepta en los nombres de bucket.
  nombre_bucket_posters = lower(format("%s-posters-%s", var.project_name, var.student_initials))
}
