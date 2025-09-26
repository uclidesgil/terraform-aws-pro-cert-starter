#!/usr/bin/env bash
set -euo pipefail

GH_ORG_OR_USER="${1:?Uso: $0 <gh_org_or_user> <repo_name>}"
REPO="${2:?Uso: $0 <gh_org_or_user> <repo_name>}"

# Crear repo y push inicial
git init
git add .
git commit -m "starter: terraform aws pro"
gh repo create "$GH_ORG_OR_USER/$REPO" --public --source=. --remote=origin --push

echo "Repo creado: https://github.com/$GH_ORG_OR_USER/$REPO"
echo "Ahora crea el Environment 'prod' en Settings > Environments y añade reviewers."
echo "Luego configura los secrets AWS_ROLE_TO_ASSUME y AWS_REGION en Settings > Secrets and variables > Actions."
