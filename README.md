# EFT AUY1103: Caso 06 CineAndes Stream

Trabajo de la Evaluación Final Transversal de Infraestructura como Código I (Duoc UC).

- Estudiante: Marcelo Plaza (mp)
- Sección: 001V
- Región: us-east-1

## Qué hay en este repositorio

| Ruta | Contenido |
|---|---|
| `main.tf` | VPC con el módulo público, security groups por módulo local, instancia, alarma y bucket |
| `variables.tf` | Variables del proyecto, incluidos los parámetros de los security groups y los flags |
| `locals.tf` | Nombres, etiquetas y cálculo de subredes con funciones internas |
| `data.tf` | Data sources de AMI y zonas de disponibilidad |
| `outputs.tf` | Salidas del despliegue |
| `backend.tf` | Backend remoto S3 con bloqueo por archivo |
| `modules/security_group` | Módulo local que reemplaza los dos security groups repetidos |
| `files/` | Plantilla de la página de ejemplo que se instala en la instancia |
| `informe/` | Informe en PDF con las capturas |
| `evidencias/capturas` | Capturas usadas en el informe |

## Cómo ejecutarlo

```bash
terraform init
terraform fmt -recursive -check -diff
terraform validate
terraform plan  -var="ambiente=dev"
terraform plan  -var="ambiente=prod"
terraform apply -var="ambiente=prod"
```

El backend apunta a un bucket de estado que ya no existe (se borró al terminar), así que para una
ejecución nueva hay que crear el bucket y cambiar `backend.tf`, o comentar ese bloque para trabajar
con estado local.

## Los cambios que hice

Están en `README_CAMBIOS.md`: los tres bugs corregidos con su antes y después, el backend y el drift,
los módulos, y las funciones y condicionales del Ítem II. El informe del `informe/` tiene el detalle
con capturas.

## Nota del laboratorio

El bucket de posters no se crea con `aws_s3_bucket` porque la política de la organización del
laboratorio bloquea `s3:GetBucketObjectLockConfiguration`. Se crea por la API dentro de un
`terraform_data` y el versionado, el cifrado y el bloqueo público van con los recursos desacoplados.
