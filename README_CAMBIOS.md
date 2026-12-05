# Cambios realizados, caso 06 CineAndes Stream

Este README documenta qué se corrigió y qué se agregó sobre el código base entregado.
El detalle completo, con capturas, está en `informe/Informe_EFT_CineAndes_Plaza_Marcelo.pdf`.

## 1. Bugs corregidos

| Bug | Cómo venía | Cómo quedó |
|---|---|---|
| AMI inválida | `main.tf`: `ami = "ami-00000000invalid"` | `ami = data.aws_ami.amazon_linux.id`, con el data source en `data.tf` |
| Bucket con guion bajo | `main.tf`: `bucket = "cineandes_posters_${var.student_initials}"` | `local.nombre_bucket_posters`, que arma `cineandes-stream-posters-mp` con `lower()` y `format()` |
| Variable inexistente | `outputs.tf`: `value = var.aws_region` | `value = var.region` |

Además, la subred única no tenía zona ni tabla de rutas (la instancia quedaba sin salida) y los dos
security groups eran bloques duplicados. Los dos puntos se resolvieron con los módulos.

## 2. Backend remoto y manejo de estado

- Bucket de estado: `tfstate-cineandes-stream-mp`, con versionado, cifrado AES256 y bloqueo de acceso público.
- `backend.tf` activo con `use_lockfile` para el bloqueo.
- Migración del estado local con `terraform init -migrate-state`.
- Drift demostrado: se cambió a mano la etiqueta `Name` de la instancia, `terraform plan` lo detectó,
  `terraform apply` lo corrigió y el plan final quedó en `No changes`.

## 3. Data sources y módulos

- `data.tf` con `aws_availability_zones` y `aws_ami` (Amazon Linux 2023).
- VPC construida con el módulo público `terraform-aws-modules/vpc/aws` (versión `~> 5.0`): dos subredes
  en zonas distintas, internet gateway, tabla de rutas y asociaciones.
- Security groups movidos al módulo local `./modules/security_group`, que recibe las reglas como lista de
  objetos y las dibuja con un bloque `dynamic`. Se usa dos veces: catálogo y transcoder.

## 4. Funciones, condicionales y parámetros

Funciones internas usadas: `lower`, `format`, `merge`, `lookup`, `cidrsubnet`, `slice` y `element`.

Condicionales:

- Tipo de instancia por ambiente (`dev` = t3.micro, `prod` = t3.small) con `lookup` y valor por defecto.
- Alarma de CPU con `count = var.habilitar_monitoreo ? 1 : 0`.
- `user_data` de la página de ejemplo con `var.habilitar_pagina_demo ? templatefile(...) : null`.
- Versionado del bucket como `var.habilitar_versionado_posters ? "Enabled" : "Suspended"`.

Parámetros nuevos en `variables.tf`: puertos y CIDR de cada security group, cantidad de zonas, mapa de
tipos de instancia y los tres flags anteriores.

## 5. Nomenclatura

Todos los recursos llevan las iniciales `mp` en el nombre o en la etiqueta `Name`, por ejemplo
`cineandes-stream-catalogo-mp`, `cineandes-stream-posters-mp` y `cineandes-stream-sg-catalogo-mp`.

## 6. Cómo ejecutar

```bash
terraform init
terraform fmt -recursive -check -diff
terraform validate
terraform plan  -var="ambiente=dev"
terraform plan  -var="ambiente=prod"
terraform apply -var="ambiente=prod"
```

## 7. Nota sobre el bucket de posters

El bucket no se crea con el recurso `aws_s3_bucket` porque la política de la organización del laboratorio
(SCP `p-zzhpzanq`) deniega `s3:GetBucketObjectLockConfiguration`, que ese recurso consulta en cada lectura:
el apply fallaba aunque el bucket alcanzara a crearse. Se crea con la API de S3 dentro de un
`terraform_data` idempotente y el versionado, el cifrado y el bloqueo público se administran con los
recursos desacoplados, que no invocan esa API.
