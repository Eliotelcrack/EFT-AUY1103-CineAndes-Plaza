region           = "us-east-1"
project_name     = "cineandes-stream"
student_initials = "mp"
ambiente         = "dev"
vpc_cidr         = "10.60.0.0/16"

# Si se deja vacío, el tipo de instancia se resuelve con lookup() según el
# ambiente (dev = t3.micro, prod = t3.small).
instance_type = ""

# Feature flags del Ítem II
habilitar_monitoreo          = true
habilitar_pagina_demo        = true
habilitar_versionado_posters = true
