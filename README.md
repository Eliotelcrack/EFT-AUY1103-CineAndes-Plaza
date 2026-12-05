# EFT AUY1103: Caso 06 CineAndes Stream

Trabajo de la Evaluación Final Transversal de Infraestructura como Código I (Duoc UC).

- Estudiante: Marcelo Plaza
- Iniciales: `mp`
- Sección: 001V
- Región: `us-east-1`

## Qué pide el caso

Depurar tres errores intencionales, activar el backend remoto y demostrar el manejo de estado,
completar los data sources, integrar el módulo público `terraform-aws-modules/vpc/aws`, aplicar
funciones y condicionales, refactorizar los security groups en un módulo local y poner las iniciales
en los recursos.

## Los tres errores y cómo quedaron

| Error | Cómo venía | Cómo quedó |
|---|---|---|
| AMI inválida | `main.tf`: `ami = "ami-00000000invalid"` | `ami = data.aws_ami.amazon_linux.id`, con el data source en `data.tf` |
| Bucket con guion bajo | `main.tf`: `bucket = "cineandes_posters_${var.student_initials}"` | `local.nombre_bucket_posters`, que arma `cineandes-stream-posters-mp` con `lower()` y `format()` |
| Variable inexistente | `outputs.tf`: `value = var.aws_region` | `value = var.region` |

Al correr `terraform validate` sobre el código original el error que aparece es
`Reference to undeclared input variable`, en `outputs.tf`. Los otros dos no llegan a `validate`: la AMI
es un texto que no corresponde a ninguna imagen y el nombre del bucket usa guiones bajos, que S3 no
acepta.

Aparte de esos tres, la subred única no tenía zona ni tabla de rutas (la instancia quedaba sin salida)
y los dos security groups eran bloques duplicados. Los dos puntos se resolvieron con los módulos.

## Backend remoto y manejo de estado

- Bucket de estado `tfstate-cineandes-stream-mp`, con versionado, cifrado AES256 y bloqueo de acceso público.
- `backend.tf` activo con `use_lockfile` para el bloqueo.
- Estado migrado con `terraform init -migrate-state`.
- Drift demostrado: cambié a mano la etiqueta `Name` de la instancia, `terraform plan` la detectó,
  `terraform apply` la corrigió y el plan final quedó en `No changes`.

## Data sources y módulos

- `data.tf` con `aws_availability_zones` y `aws_ami` (Amazon Linux 2023).
- La red la arma el módulo público `terraform-aws-modules/vpc/aws` (versión `~> 5.0`): dos subredes en
  zonas distintas, internet gateway, tabla de rutas y asociaciones.
- Los security groups están en el módulo local `./modules/security_group`, que recibe las reglas como
  lista de objetos y las dibuja con un bloque `dynamic`. Se usa dos veces: catálogo y transcoder.

## Funciones y condicionales

Funciones internas: `lower`, `format`, `merge`, `lookup`, `cidrsubnet`, `slice` y `element`.

Condicionales:

- Tipo de instancia por ambiente: `dev` usa t3.micro y `prod` t3.small, resuelto con `lookup`.
- Alarma de CPU con `count = var.habilitar_monitoreo ? 1 : 0`.
- Página de ejemplo con `var.habilitar_pagina_demo ? templatefile(...) : null`.
- Versionado del bucket según `var.habilitar_versionado_posters`.

## Cómo ejecutar

```bash
terraform init
terraform fmt -recursive -check -diff
terraform validate
terraform plan  -var="ambiente=dev"
terraform plan  -var="ambiente=prod"
terraform apply -var="ambiente=prod"
```

El backend apunta a un bucket que ya no existe (se borró al terminar la evaluación), así que para una
ejecución nueva hay que crear el bucket y ajustar `backend.tf`, o comentar ese bloque para trabajar con
estado local.

## Evidencias

Las capturas están dentro del informe, en `informe/Informe_EFT_CineAndes_Plaza_Marcelo.pdf`, cada una
con su pie de figura: el formato y la validación, los dos planes dev y prod, el backend en S3, el drift,
las salidas del despliegue, la respuesta HTTP, la página en el navegador y el destroy.

## Nota sobre el bucket de posters

El bucket no se crea con `aws_s3_bucket` porque la política de la organización del laboratorio
(SCP `p-zzhpzanq`) deniega `s3:GetBucketObjectLockConfiguration`, que ese recurso consulta en cada
lectura: el apply fallaba aunque el bucket alcanzara a crearse. Se crea con la API de S3 dentro de un
`terraform_data` idempotente, y el versionado, el cifrado y el bloqueo público van con los recursos
desacoplados, que no invocan esa API.
