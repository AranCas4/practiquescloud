# main.tf - Infraestructura Pt1.5
# Crea VPC, subredes públicas/privadas, IGW, rutas, SG, EC2 y S3 condicional

# ---------------------------------------------------------
# VPC principal del proyecto
# ---------------------------------------------------------
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name    = "${var.project_name}-vpc"
    Project = var.project_name
  }
}

# ---------------------------------------------------------
# Subredes públicas (2 por defecto, controlado por subnet_count)
# Se usa count para crear dinámicamente según var.subnet_count
# ---------------------------------------------------------
resource "aws_subnet" "public" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.project_name}-public-${count.index + 1}"
    Project = var.project_name
    Tier    = "public"
  }
}

# ---------------------------------------------------------
# Subredes privadas (2 por defecto, controlado por subnet_count)
# Se usa count para crear dinámicamente según var.subnet_count
# ---------------------------------------------------------
resource "aws_subnet" "private" {
  count             = var.subnet_count
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + var.subnet_count)
  availability_zone = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]

  tags = {
    Name    = "${var.project_name}-private-${count.index + 1}"
    Project = var.project_name
    Tier    = "private"
  }
}

# Datos de las AZ disponibles en la región
data "aws_availability_zones" "available" {
  state = "available"
}

# ---------------------------------------------------------
# Internet Gateway (IGW) asociado a la VPC
# Permite salida a Internet para las subredes públicas
# ---------------------------------------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-igw"
    Project = var.project_name
  }
}

# ---------------------------------------------------------
# Tabla de rutas pública con ruta por defecto hacia el IGW
# ---------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name    = "${var.project_name}-public-rt"
    Project = var.project_name
  }

  # Depende explícitamente del IGW para asegurar el orden de creación
  depends_on = [aws_internet_gateway.igw]
}

# ---------------------------------------------------------
# Asociación de la tabla de rutas pública a cada subnet pública
# ---------------------------------------------------------
resource "aws_route_table_association" "public" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# ---------------------------------------------------------
# Security Group de las instancias
# Reglas:
# - HTTP (80) desde cualquier IP
# - SSH (22) solo desde var.my_ip
# - ICMP solo desde la red interna de la VPC (var.vpc_cidr)
# - Egress total a cualquier IP
# ---------------------------------------------------------
resource "aws_security_group" "instances_sg" {
  name        = "${var.project_name}-sg"
  description = "SG para instancias: HTTP publico, SSH restringido, ICMP solo VPC"
  vpc_id      = aws_vpc.main.id

  # HTTP desde cualquier IP
  ingress {
    description = "HTTP desde cualquier IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH solo desde la IP/rango definido en var.my_ip
  ingress {
    description = "SSH solo desde my_ip"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # ICMP solo desde la red interna de la VPC
  ingress {
    description = "ICMP solo desde la VPC interna"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Egress: permite todo el tráfico de salida a cualquier IP
  egress {
    description = "Todo el trafico de salida permitido"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-sg"
    Project = var.project_name
  }

  # Asegura que la VPC exista antes de crear el SG
  depends_on = [aws_vpc.main]
}

# ---------------------------------------------------------
# Instancias EC2 públicas
# Se crean instance_count instancias por cada subnet pública
# ---------------------------------------------------------
resource "aws_instance" "public" {
  count                       = var.instance_count * var.subnet_count
  ami                         = var.instance_ami
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[count.index % var.subnet_count].id
  vpc_security_group_ids      = [aws_security_group.instances_sg.id]
  associate_public_ip_address = true

  tags = {
    Name    = "${var.project_name}-public-${count.index + 1}"
    Project = var.project_name
    Tier    = "public"
  }

  # Depende del IGW y la tabla de rutas para garantizar conectividad
  depends_on = [aws_internet_gateway.igw, aws_route_table_association.public]
}

# ---------------------------------------------------------
# Instancias EC2 privadas
# Se crean instance_count instancias por cada subnet privada
# ---------------------------------------------------------
resource "aws_instance" "private" {
  count                  = var.instance_count * var.subnet_count
  ami                    = var.instance_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[count.index % var.subnet_count].id
  vpc_security_group_ids = [aws_security_group.instances_sg.id]

  tags = {
    Name    = "${var.project_name}-private-${count.index + 1}"
    Project = var.project_name
    Tier    = "private"
  }

  # Depende del SG para garantizar que las reglas existen antes
  depends_on = [aws_security_group.instances_sg]
}

# ---------------------------------------------------------
# Bucket S3 condicional
# Solo se crea si var.create_s3_bucket es true
# ---------------------------------------------------------
resource "aws_s3_bucket" "project_bucket" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = lower("${var.project_name}-${data.aws_caller_identity.current.account_id}-bucket")

  tags = {
    Name    = "${var.project_name}-bucket"
    Project = var.project_name
  }
}

# Identidad de la cuenta AWS (para nombre único del bucket S3)
data "aws_caller_identity" "current" {}
