output "vpc_id" {
  description = "ID de la VPC principal"
  value       = module.vpc.vpc_id
}

output "deployed_region" {
  description = "Región de despliegue"
  value       = var.region
}

output "subredes_publicas" {
  description = "IDs de las subredes públicas creadas por el módulo de VPC"
  value       = module.vpc.public_subnets
}

output "zonas" {
  description = "Zonas de disponibilidad usadas"
  value       = local.zonas
}

output "instancia" {
  description = "Datos de la instancia del catálogo"
  value = {
    id         = aws_instance.app.id
    nombre     = aws_instance.app.tags["Name"]
    tipo       = aws_instance.app.instance_type
    zona       = aws_instance.app.availability_zone
    ip_publica = aws_instance.app.public_ip
  }
}

output "sitio_catalogo" {
  description = "URL para abrir el catálogo desde el navegador"
  value       = format("http://%s/", aws_instance.app.public_ip)
}

output "bucket_posters" {
  description = "Bucket donde se guardan los posters"
  value = {
    nombre = local.nombre_bucket_posters
    arn    = format("arn:aws:s3:::%s", local.nombre_bucket_posters)
  }
}

output "security_groups" {
  description = "Security groups creados con el módulo local"
  value = {
    catalogo   = module.sg_catalogo.id
    transcoder = module.sg_transcoder.id
  }
}

output "monitoreo" {
  description = "Indica si se creó la alarma de CPU"
  value       = var.habilitar_monitoreo
}
