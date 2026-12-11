# Variables del proyecto - Pt1.5
# Variable: región de AWS donde se desplegarán los recursos
variable "region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

# Variable: nombre del proyecto, usado para etiquetar y nombrar recursos
variable "project_name" {
  description = "Nombre del proyecto para etiquetar los recursos"
  type        = string
  default     = "pt1-5-aranc"
}

# Variable: número de instancias por subnet
variable "instance_count" {
  description = "Define cuántas instancias se crean por cada subnet"
  type        = number
  default     = 1
}

# Variable: número de subnets por tipo (públicas y privadas)
variable "subnet_count" {
  description = "Define cuántas subnets hay por cada tipo (públicas y privadas)"
  type        = number
  default     = 2
}

# Variable: tipo de instancia EC2
variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

# Variable: AMI de la instancia
variable "instance_ami" {
  description = "AMI ID para las instancias EC2 (Amazon Linux 2023 en us-east-1 por defecto)"
  type        = string
  default     = "ami-0c02fb55956c7d316"
}

# Variable: crear bucket S3 condicionalmente
variable "create_s3_bucket" {
  description = "Indica si se debe crear el bucket S3 (true/false)"
  type        = bool
  default     = true
}

# Variable: CIDR de la VPC
variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC (10.0.0.0 con máscara 255.255.0.0)"
  type        = string
  default     = "10.0.0.0/16"
}

# Variable: IP/rango permitido para SSH
variable "my_ip" {
  description = "CIDR permitido para conexiones SSH. Por defecto todas las redes"
  type        = string
  default     = "0.0.0.0/0"
}
