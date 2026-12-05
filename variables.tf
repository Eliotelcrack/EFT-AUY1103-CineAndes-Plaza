variable "region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "cineandes-stream"
}

variable "student_initials" {
  description = "Iniciales del estudiante para nomenclatura única"
  type        = string
  default     = "mp"
}

variable "ambiente" {
  description = "Ambiente de despliegue (dev o prod)"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "Bloque CIDR principal de la VPC"
  type        = string
  default     = "10.60.0.0/16"
}

variable "instance_type" {
  description = "Tipo de instancia EC2 (parametrizar con mapa/condicional por ambiente en Ítem II)"
  type        = string
  default     = "t3.small"
}

# TODO (Ítem II): Agrega variables para parametrizar políticas de seguridad (ej. CIDRs permitidos, puertos)
# y feature flags booleanos (ej. habilitar_monitoreo, habilitar_backup).

variable "cantidad_zonas" {
  description = "Cantidad de zonas de disponibilidad para la VPC multi-AZ"
  type        = number
  default     = 2

  validation {
    condition     = var.cantidad_zonas >= 2 && var.cantidad_zonas <= 4
    error_message = "Se requieren al menos 2 zonas de disponibilidad."
  }
}

variable "tipos_instancia" {
  description = "Tipo de instancia por ambiente, usado con lookup() cuando instance_type viene vacío"
  type        = map(string)
  default = {
    dev  = "t3.micro"
    prod = "t3.small"
  }
}

variable "puerto_catalogo" {
  description = "Puerto HTTP del catálogo web"
  type        = number
  default     = 80
}

variable "puerto_transcoder" {
  description = "Puerto de la API de transcodificación"
  type        = number
  default     = 9000
}

variable "cidr_catalogo" {
  description = "Origen permitido hacia el catálogo web"
  type        = string
  default     = "0.0.0.0/0"
}

variable "cidr_transcoder" {
  description = "Origen permitido hacia la API de transcodificación"
  type        = string
  default     = "10.0.0.0/8"
}

variable "habilitar_monitoreo" {
  description = "Crea la alarma de CPU de la instancia"
  type        = bool
  default     = true
}

variable "habilitar_pagina_demo" {
  description = "Instala Apache y publica una página de ejemplo en la instancia"
  type        = bool
  default     = true
}

variable "habilitar_versionado_posters" {
  description = "Activa el versionado del bucket de posters"
  type        = bool
  default     = true
}
