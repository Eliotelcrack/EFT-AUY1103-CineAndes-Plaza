# ==============================================================================
# Módulo local de security group
# Reemplaza los bloques repetidos que estaban en main.tf. Las reglas llegan
# como una lista de objetos y se dibujan con un bloque dynamic.
# ==============================================================================

resource "aws_security_group" "this" {
  name        = var.nombre
  description = var.descripcion
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      description = ingress.value.description
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  dynamic "egress" {
    for_each = var.egress ? [1] : []
    content {
      description = "Salida libre"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  tags = merge(var.etiquetas, { Name = var.nombre })
}
