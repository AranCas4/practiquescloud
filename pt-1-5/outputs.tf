# outputs.tf - Salidas de la infraestructura

# IDs de las instancias públicas
output "public_instance_ids" {
  description = "IDs de las instancias EC2 públicas"
  value       = aws_instance.public[*].id
}

# IPs públicas de las instancias públicas
output "public_instance_public_ips" {
  description = "IPs públicas de las instancias EC2 públicas"
  value       = aws_instance.public[*].public_ip
}

# IPs privadas de las instancias públicas
output "public_instance_private_ips" {
  description = "IPs privadas de las instancias EC2 públicas"
  value       = aws_instance.public[*].private_ip
}

# IDs de las instancias privadas
output "private_instance_ids" {
  description = "IDs de las instancias EC2 privadas"
  value       = aws_instance.private[*].id
}

# IPs privadas de las instancias privadas
output "private_instance_private_ips" {
  description = "IPs privadas de las instancias EC2 privadas"
  value       = aws_instance.private[*].private_ip
}

# Nombre del bucket S3 (si se ha creado). Protegido ante create_s3_bucket=false
output "s3_bucket_name" {
  description = "Nombre del bucket S3 creado (null si no se creó)"
  value       = var.create_s3_bucket ? aws_s3_bucket.project_bucket[0].bucket : null
}
