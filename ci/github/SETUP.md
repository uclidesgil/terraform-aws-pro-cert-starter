# GitHub + AWS OIDC (sin secretos)
Estos pasos crean el **rol de AWS** confiable para GitHub Actions mediante **OIDC**, y configuran el repo con un **Environment `prod`** que exige aprobación antes del `apply`.

## 1) Crear y subir el repo a GitHub
Requisitos: `gh` CLI autenticado (`gh auth login`) y `git`.
```bash
REPO=terraform-aws-pro-cert-starter
GH_ORG_OR_USER="<tu_usuario_o_org>"

cd "$(dirname "$0")/../.."
git init
git add .
git commit -m "starter: terraform aws pro"
gh repo create "$GH_ORG_OR_USER/$REPO" --public --source=. --remote=origin --push
```

## 2) Crear Environment `prod` (con aprobación requerida)
En la UI de GitHub: *Settings > Environments > New environment* llamado `prod`.
- Añade *Required reviewers* (tú u otro aprobador).

> También puedes hacerlo por API, pero la UI es más simple.

## 3) Crear el Proveedor OIDC (si tu cuenta aún no lo tiene)
En la mayoría de cuentas nuevas ya existe. Verifica en AWS IAM > Identity providers: `token.actions.githubusercontent.com`.

Para crearlo por CLI:
```bash
aws iam create-open-id-connect-provider   --url https://token.actions.githubusercontent.com   --client-id-list sts.amazonaws.com   --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

## 4) Crear Rol IAM para Terraform vía Actions
Edita los placeholders y ejecuta:

```bash
AWS_ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
GH_ORG_OR_USER="<tu_usuario_o_org>"
REPO="terraform-aws-pro-cert-starter"

cat > /tmp/gh-trust.json <<'JSON'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": { "Federated": "arn:aws:iam::AWS_ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com" },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": [
            "repo:GH_ORG_OR_USER/REPO:ref:refs/heads/main",
            "repo:GH_ORG_OR_USER/REPO:environment:prod"
          ]
        }
      }
    }
  ]
}
JSON

sed -i "s/AWS_ACCOUNT_ID/$AWS_ACCOUNT_ID/g" /tmp/gh-trust.json
sed -i "s/GH_ORG_OR_USER/$GH_ORG_OR_USER/g" /tmp/gh-trust.json
sed -i "s/REPO/$REPO/g" /tmp/gh-trust.json

aws iam create-role   --role-name "TerraformActionsRole"   --assume-role-policy-document file:///tmp/gh-trust.json
```

## 5) Adjuntar una política mínima para laboratorio
**Opción A (recomendada para labs):** Política administrada *PowerUserAccess* (sin IAM admin).
```bash
aws iam attach-role-policy   --role-name TerraformActionsRole   --policy-arn arn:aws:iam::aws:policy/PowerUserAccess
```

**Opción B (personalizada):** crea una policy con permisos acotados a servicios que usarás.
Archivo ejemplo: `ci/iam/terraform-policy.json`. Para crearla y adjuntarla:
```bash
aws iam create-policy --policy-name TerraformActionsPolicy   --policy-document file://ci/iam/terraform-policy.json
aws iam attach-role-policy --role-name TerraformActionsRole   --policy-arn arn:aws:iam::${AWS_ACCOUNT_ID}:policy/TerraformActionsPolicy
```

## 6) Configurar secretos del repo
En *Settings > Secrets and variables > Actions > Repository secrets* crea:
- `AWS_ROLE_TO_ASSUME` = `arn:aws:iam::<account_id>:role/TerraformActionsRole`
- `AWS_REGION` = p.ej. `us-east-1`

## 7) Probar los workflows
- En cada PR a `main`, corre el workflow **terraform** (plan).
- Para aplicar: *Actions > terraform-apply > Run workflow* (elige el directorio). Requiere **aprobación** del environment `prod`.
