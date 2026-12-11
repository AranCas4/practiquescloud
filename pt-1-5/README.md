# Práctica Pt 1.5 - Cloud Computing (AWS con Terraform)

**Alumno:** Aran Casals (vazquez.casals.aran@gmail.com)  
**Módulo:** OPT Cloud Computing - ASIX2  
**Práctica:** A1 RA1 - Pt1.5

## Objetivo
Desplegar una infraestructura básica en AWS usando Terraform que incluye:
- 1 VPC con CIDR configurable
- 2 subredes públicas y 2 subredes privadas (dinámicas con `count`)
- Internet Gateway y tabla de rutas para las subredes públicas
- Security Group con reglas de HTTP, SSH restringido, ICMP solo interno y egress total
- Instancias EC2 públicas y privadas (cantidad configurable)
- Bucket S3 creado condicionalmente mediante variable booleana

## Estructura del proyecto
```
pt-1-5/
├── assets/          # Capturas/diagramas (opcional)
├── captures/        # Capturas de la ejecución y evidencias
├── README.md        # Este documento
├── main.tf          # Recursos principales
├── variables.tf     # Variables de entrada
├── outputs.tf       # Salidas
└── provider.tf      # Configuración del provider AWS
```

## Requisitos previos
- Terraform >= 1.5
- AWS CLI v2 configurado
- Credenciales de AWS Academy Learner Lab (variables de entorno o `~/.aws/credentials`)

## Configuración de credenciales (AWS Academy Learner Lab)
Antes de ejecutar Terraform hay que pegar las credenciales del Lab en `~/.aws/credentials`:

```ini
[default]
aws_access_key_id=ASIA...
aws_secret_access_key=...
aws_session_token=...
```

Y la región por defecto en `~/.aws/config`:
```ini
[default]
region=us-east-1
output=json
```

> **Importante:** Las credenciales del Learner Lab son temporales (caducan al acabar la sesión). Hay que renovarlas cada vez que se inicia el laboratorio.

## Paso 1 - Inicialización
```bash
cd pt-1-5
terraform init
```
Descarga el provider `hashicorp/aws` y prepara el directorio de trabajo.

## Paso 2 - Validación y formato
```bash
terraform fmt
terraform validate
```
`fmt` formatea los ficheros y `validate` comprueba la sintaxis.

## Paso 3 - Plan de ejecución
```bash
terraform plan -out=tfplan
```
Muestra los recursos que se crearán (VPC, 4 subnets, IGW, route table, SG, 4 EC2, 1 S3).

## Paso 4 - Aplicar la infraestructura
```bash
terraform apply tfplan
```
Crea los recursos en AWS. Al finalizar se muestran los outputs (IDs e IPs de instancias y nombre del bucket).

## Paso 5 - Verificación
- En la consola de AWS (VPC/EC2/S3) se comprueba que los recursos existen y tienen los tags `Project`.
- Con `terraform output` se listan las IPs públicas/privadas y el nombre del bucket.

## Paso 6 - Limpieza (obligatorio en Learner Lab)
```bash
terraform destroy -auto-approve
```
Elimina todos los recursos creados para dejar el AWS Academy Learner Lab limpio y evitar consumo de crédito.

## Variables destacadas
| Variable | Descripción | Valor por defecto |
|---|---|---|
| `region` | Región AWS | `us-east-1` |
| `project_name` | Nombre del proyecto | `pt1-5-aranc` |
| `instance_count` | Instancias por subnet | `1` |
| `subnet_count` | Subnets por tipo (pub/priv) | `2` |
| `instance_type` | Tipo de EC2 | `t3.micro` |
| `instance_ami` | AMI de la instancia | `ami-0c02fb55956c7d316` |
| `create_s3_bucket` | Crear bucket S3 | `true` |
| `vpc_cidr` | CIDR de la VPC | `10.0.0.0/16` |
| `my_ip` | CIDR permitido para SSH | `0.0.0.0/0` |

## Notas
- El bucket S3 se nombra con el patrón `<project_name>-<account_id>-bucket` en minúsculas para garantizar unicidad global.
- Las reglas del Security Group cumplen el enunciado: HTTP abierto, SSH restringido a `my_ip`, ICMP solo desde la VPC interna, y egress total.
- Se usa `depends_on` en la route table, las asociaciones y las instancias para garantizar un orden de creación correcto.
