# ==============================================================================
# CineAndes Stream - infraestructura principal
# La red se arma con el módulo público terraform-aws-modules/vpc/aws y los
# security groups con el módulo local ./modules/security_group, así no queda
# ningún bloque de red ni de firewall repetido en este archivo.
# ==============================================================================

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = local.nombre_base
  cidr = var.vpc_cidr

  azs            = local.zonas
  public_subnets = local.subredes_publicas

  enable_dns_hostnames    = true
  enable_dns_support      = true
  map_public_ip_on_launch = true

  enable_nat_gateway = false
  enable_vpn_gateway = false

  tags = local.etiquetas
}

# ==============================================================================
# Security groups (módulo local reutilizable)
# ==============================================================================

module "sg_catalogo" {
  source = "./modules/security_group"

  nombre      = lower(format("%s-sg-catalogo-%s", var.project_name, var.student_initials))
  descripcion = "Acceso HTTP al catalogo de CineAndes"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = [
    {
      description = "HTTP catalogo"
      from_port   = var.puerto_catalogo
      to_port     = var.puerto_catalogo
      protocol    = "tcp"
      cidr_blocks = [var.cidr_catalogo]
    }
  ]

  etiquetas = local.etiquetas
}

module "sg_transcoder" {
  source = "./modules/security_group"

  nombre      = lower(format("%s-sg-transcoder-%s", var.project_name, var.student_initials))
  descripcion = "API de cola de transcodificacion de CineAndes"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = [
    {
      description = "API transcoder"
      from_port   = var.puerto_transcoder
      to_port     = var.puerto_transcoder
      protocol    = "tcp"
      cidr_blocks = [var.cidr_transcoder]
    }
  ]

  etiquetas = local.etiquetas
}

# ==============================================================================
# Instancia principal del catálogo
# La AMI sale del data source y el tipo de instancia del mapa por ambiente.
# ==============================================================================

resource "aws_instance" "app" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = local.tipo_instancia
  subnet_id              = element(module.vpc.public_subnets, 0)
  vpc_security_group_ids = [module.sg_catalogo.id]

  user_data = var.habilitar_pagina_demo ? templatefile("${path.module}/files/demo.sh.tftpl", {
    nombre_servidor = lower(format("%s-catalogo-%s", var.project_name, var.student_initials))
    ambiente        = var.ambiente
    tipo_instancia  = local.tipo_instancia
    zona            = element(local.zonas, 0)
    iniciales       = var.student_initials
  }) : null

  tags = merge(local.etiquetas, {
    Name = lower(format("%s-catalogo-%s", var.project_name, var.student_initials))
  })
}

# ==============================================================================
# Monitoreo (feature flag: solo se crea si habilitar_monitoreo es true)
# ==============================================================================

resource "aws_cloudwatch_metric_alarm" "cpu_catalogo" {
  count = var.habilitar_monitoreo ? 1 : 0

  alarm_name          = lower(format("%s-cpu-%s", local.nombre_base, var.ambiente))
  alarm_description   = "CPU alta en la instancia del catalogo de CineAndes"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = local.etiquetas
}

# ==============================================================================
# Almacenamiento de posters
#
# El bucket se crea con la API de S3 y no con el recurso aws_s3_bucket porque
# la política de la organización del laboratorio (SCP p-zzhpzanq) deniega
# s3:GetBucketObjectLockConfiguration, que ese recurso consulta en cada
# lectura: el apply falla aunque el bucket alcance a crearse. El resto de la
# configuración (versionado, cifrado y bloqueo público) sí va con los recursos
# desacoplados, que no usan esa llamada.
# ==============================================================================

resource "terraform_data" "posters" {
  input = {
    nombre = local.nombre_bucket_posters
    region = var.region
  }

  provisioner "local-exec" {
    interpreter = ["powershell.exe", "-NoProfile", "-Command"]
    command     = <<-EOT
      $salida = aws s3api create-bucket --bucket ${self.input.nombre} --region ${self.input.region} 2>&1 | Out-String
      if ($salida -match "BucketAlreadyOwnedByYou") { exit 0 }
      if ($salida -match "An error occurred") { Write-Output $salida; exit 1 }
      exit 0
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["powershell.exe", "-NoProfile", "-Command"]
    command     = "aws s3 rm s3://${self.input.nombre} --recursive --quiet; aws s3 rb s3://${self.input.nombre} --force"
  }
}

resource "aws_s3_bucket_versioning" "posters" {
  bucket = local.nombre_bucket_posters

  versioning_configuration {
    status = var.habilitar_versionado_posters ? "Enabled" : "Suspended"
  }

  depends_on = [terraform_data.posters]
}

resource "aws_s3_bucket_server_side_encryption_configuration" "posters" {
  bucket = local.nombre_bucket_posters

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }

  depends_on = [terraform_data.posters]
}

resource "aws_s3_bucket_public_access_block" "posters" {
  bucket = local.nombre_bucket_posters

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [terraform_data.posters]
}
