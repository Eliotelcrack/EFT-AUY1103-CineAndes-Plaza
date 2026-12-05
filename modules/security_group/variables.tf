variable "nombre" {
  description = "Nombre del security group"
  type        = string
}

variable "descripcion" {
  description = "Descripción del security group"
  type        = string
  default     = "Security group administrado por el módulo local"
}

variable "vpc_id" {
  description = "VPC donde se crea el security group"
  type        = string
}

variable "ingress_rules" {
  description = "Reglas de entrada del security group"
  type = list(object({
    description = string
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "egress" {
  description = "Si es true agrega una regla de salida abierta"
  type        = bool
  default     = true
}

variable "etiquetas" {
  description = "Etiquetas adicionales"
  type        = map(string)
  default     = {}
}
