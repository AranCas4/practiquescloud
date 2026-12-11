# Pt1.5 — Infraestructura bàsica a AWS amb Terraform

**Alumne:** Aran Casals (vazquez.casals.aran@gmail.com)  
**Mòdul:** OPT Cloud Computing · ASIX2  
**Pràctica:** A1 RA1 · Pt1.5

## Objectiu

Desplegar una infraestructura bàsica a AWS amb Terraform que inclou:
- 1 VPC amb CIDR configurable
- 2 subxarxes públiques i 2 subxarxes privades (dinàmiques amb `count`)
- Internet Gateway i taula de rutes per a les subxarxes públiques
- Security Group amb regles d'HTTP, SSH restringit, ICMP només intern i egress total
- Instàncies EC2 públiques i privades (quantitat configurable)
- Bucket S3 creat condicionalment mitjançant una variable booleana

| Paràmetre | Valor |
|---|---|
| Regió | `us-east-1` (N. Virginia) |
| VPC | `10.0.0.0/16` |
| Subxarxes públiques | 2 (`10.0.0.0/24`, `10.0.1.0/24`) |
| Subxarxes privades | 2 (`10.0.2.0/24`, `10.0.3.0/24`) |
| Internet Gateway | `pt1-5-aranc-igw` · ruta `0.0.0.0/0` |
| Security Group | HTTP 80 (0.0.0.0/0) · SSH 22 (`var.my_ip`) · ICMP només VPC · egress total |
| Instàncies | 2 públiques + 2 privades · `t3.micro` · Amazon Linux 2023 |
| Bucket S3 | `pt1-5-aranc-500051911953-bucket` (condicional) |
| Recursos creats | **15** (`terraform plan`) / **14 destruïts** (`terraform destroy`) |

---

## Estructura de la carpeta

```
pt-1-5/
├── assets/                         # captures de l'execució
│   ├── 01_terraform_init_validate.png
│   ├── 02_terraform_plan.png
│   ├── 03_terraform_apply.png
│   ├── 04_outputs_verificacion.png
│   └── 05_terraform_destroy_limpieza.png
├── README.md                       # aquest document
├── main.tf                         # recursos principals
├── variables.tf                    # variables d'entrada
├── outputs.tf                      # sortides
└── provider.tf                     # configuració del provider AWS
```

## Requisits previs

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5
- AWS CLI v2 configurat
- Credencials d'AWS Academy Learner Lab (variables d'entorn o `~/.aws/credentials`)

## Configuració de credencials (AWS Academy Learner Lab)

Abans d'executar Terraform cal configurar les credencials del lab a `~/.aws/credentials`:

```ini
[default]
aws_access_key_id=ASIA...
aws_secret_access_key=...
aws_session_token=...
```

I la regió per defecte a `~/.aws/config`:
```ini
[default]
region = us-east-1
output = json
```

> **Important:** Les credencials del Learner Lab són temporals (caduquen en acabar la sessió). Cal renovar-les cada vegada que s'inicia el laboratori.

## Passos d'execució

### 1. Inicialització
```bash
cd pt-1-5
terraform init
```
Descarrega el provider `hashicorp/aws` i prepara el directori de treball.

### 2. Format i validació
```bash
terraform fmt -recursive
terraform validate
```
`fmt` formata els fitxers i `validate` comprova la sintaxi.

![terraform init/validate](assets/01_terraform_init_validate.png)

### 3. Pla d'execució
```bash
terraform plan -out=tfplan
```
Mostra els recursos que es crearan (VPC, 4 subxarxes, IGW, taula de rutes, SG, 4 EC2, 1 S3).

![terraform plan](assets/02_terraform_plan.png)

### 4. Aplicar la infraestructura
```bash
terraform apply tfplan
```
Crea els recursos a AWS. En finalitzar es mostren els outputs (IDs i IPs de les instàncies i nom del bucket).

![terraform apply](assets/03_terraform_apply.png)

### 5. Verificació
- A la consola d'AWS (VPC/EC2/S3) es comprova que els recursos existeixen i tenen els tags `Project`.
- Amb `terraform output` es llisten les IPs públiques/privades i el nom del bucket.

![outputs i verificació](assets/04_outputs_verificacion.png)

### 6. Neteja (obligatori al Learner Lab)
```bash
terraform destroy -auto-approve
```
Elimina tots els recursos creats per deixar l'AWS Academy Learner Lab net i evitar consum de crèdit.

![destroy i neteja](assets/05_terraform_destroy_limpieza.png)

## Variables destacades

| Variable | Descripció | Valor per defecte |
|---|---|---|
| `region` | Regió AWS | `us-east-1` |
| `project_name` | Nom del projecte | `pt1-5-aranc` |
| `instance_count` | Instàncies per subnet | `1` |
| `subnet_count` | Subxarxes per tipus (pub/priv) | `2` |
| `instance_type` | Tipus d'EC2 | `t3.micro` |
| `instance_ami` | AMI de la instància | `ami-0c02fb55956c7d316` |
| `create_s3_bucket` | Crear bucket S3 | `true` |
| `vpc_cidr` | CIDR de la VPC | `10.0.0.0/16` |
| `my_ip` | CIDR permès per a SSH | `0.0.0.0/0` |

## Notes

- El bucket S3 es nomena amb el patró `<project_name>-<account_id>-bucket` en minúscules per garantir unicitat global.
- Les regles del Security Group compleixen l'enunciat: HTTP obert, SSH restringit a `my_ip`, ICMP només des de la VPC interna, i egress total.
- Es fa servir `depends_on` a la taula de rutes, les associacions i les instàncies per garantir un ordre de creació correcte.
- **Incidència Learner Lab:** el bucket S3 es va crear correctament, però el provider va fallar en llegir `GetObjectLockConfiguration` per una SCP del laboratori. Es va resoldre traient el bucket de l'estat (`terraform state rm`) i eliminant-lo manualment amb `aws s3 rb --force` abans del `destroy`. La resta de recursos (14) es van destruir correctament.
