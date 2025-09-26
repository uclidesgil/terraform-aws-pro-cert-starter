## Ejercicio 6 – Pipeline CI/CD para Terraform
- Agrega un job `apply` protegido por **GitHub Environments** (aprobación manual).
- Publica el plan como comentario en el PR (usa `hashicorp/setup-terraform` + `terraform plan -no-color`).

**Criterios de éxito**
- `plan` en cada PR.
- `apply` sólo en `main` y ambientes protegidos.
