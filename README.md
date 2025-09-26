# Terraform AWS Professional Certification – Starter Kit

Este repo plantilla te ayuda a practicar para la certificación **Terraform Authoring & Operations Professional** con foco en **AWS**. Incluye:
- **Estructura base** (módulos, ambientes, CI/CD, linters)
- **7 ejercicios** con criterios de aceptación
- **Pipeline** de GitHub Actions (fmt/validate/tflint/plan)
- **Políticas** (OPA/Rego) de ejemplo para etiquetado y tamaños de instancias
- **Bootstrap** script para backend S3 + DynamoDB (state locking)

> Sugerencia: crea 3 ramas por entorno (`dev`, `stage`, `prod`) o usa workspaces. El pipeline está listo para gatear `apply` solo en `main`/entornos protegidos.

## Estructura
```
.
├── .github/workflows/terraform.yml
├── .pre-commit-config.yaml
├── .tflint.hcl
├── .gitignore
├── LICENSE
├── README.md
├── checklist.md
├── scripts/bootstrap_s3_dynamodb.sh
├── policies/rego/  (opa)
├── modules/
│   ├── vpc/
│   └── service_web/
├── exercises/
│   ├── 1-backend-workspaces/
│   ├── 2-vpc-module/
│   ├── 3-alb-asg-ec2/
│   ├── 4-rds-secrets/
│   ├── 5-observability-costs/
│   ├── 6-cicd/
│   └── 7-policies/
└── environments/
    ├── dev/
    ├── stage/
    └── prod/
```

## Requisitos
- Terraform >= 1.6
- AWS CLI configurado (perfil con permisos para S3, DynamoDB, VPC, EC2, RDS, IAM, CloudWatch, KMS)
- tflint, checkov, pre-commit (opcional)

## Inicio rápido
1) Crea el backend para estado remoto:
```bash
aws configure # si no lo hiciste
./scripts/bootstrap_s3_dynamodb.sh <aws-region> <bucket-name> <dynamo-table-name>
```
2) Ajusta `environments/*/terraform.tfvars` y `variables.tf` según tus cuentas/ARNs.
3) Activa pre-commit:
```bash
pip install pre-commit
pre-commit install
```
4) Ejecuta el **Ejercicio 1** en `exercises/1-backend-workspaces` con:
```bash
terraform init -backend-config=backend.hcl
terraform workspace new dev || true
terraform workspace select dev
terraform apply -var-file=../../environments/dev/terraform.tfvars
```

## Notas
- El backend de Terraform no admite variables del mismo árbol; por eso usamos `backend.hcl` + `-backend-config`.
- Para aplicar en CI, usa **Environments protegidos** en GitHub y requerir aprobación para `apply` o ejecuta `apply` manual local en `prod`.
