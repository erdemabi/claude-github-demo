#!/usr/bin/env bash
# Kullanım: claude-azure.sh <kontrol|kur|prod-rol|loglar> <resource-group> [github-owner]
# Hiçbir şey silmez. Yalnızca F1 (ücretsiz) plan açar.
set -euo pipefail
cmd=${1:?komut}; RG=${2:?resource group}; OWNER=${3:-}
DIR=$(cd "$(dirname "$0")" && pwd)

deploy() { # $1 = assignProdRole
  : "${OWNER:?github owner gerekli}"
  ids=$(gh api "repos/$OWNER/claude-github-demo" --jq '"\(.owner.login)@\(.owner.id)/\(.name)@\(.id)"')
  az deployment group create -g "$RG" -n claude-deploy -f "$DIR/claude-azuredeploy.json" \
    -p githubSubjectDev="repo:$ids:environment:dev" githubSubjectProd="repo:$ids:environment:prod" assignProdRole="$1" \
    --query properties.outputs -o json
}

case $cmd in
  kontrol)
    az account show --query '{sub:name,state:state}' -o table
    az group show -n "$RG" --query '{rg:name,location:location}' -o table
    az webapp list-runtimes --os linux -o tsv | grep -i node
    az role assignment list --assignee "$(az ad signed-in-user show --query id -o tsv)" --all --include-inherited --include-groups \
      --query '[].{rol:roleDefinitionName,kapsam:scope}' -o table || echo "Rol listesi okunamadı"
    echo "Role assignment için Owner ya da User Access Administrator gerekir."
    az deployment group validate -g "$RG" -f "$DIR/claude-azuredeploy.json" \
      -p githubSubjectDev=x githubSubjectProd=y --query properties.provisioningState -o tsv
    ;;
  kur) deploy false ;;
  prod-rol) deploy true ;;
  loglar)
    for app in $(az webapp list -g "$RG" --query "[?starts_with(name,'claude-')].name" -o tsv); do
      az webapp log config -g "$RG" -n "$app" --docker-container-logging filesystem -o none
    done ;;
  *) echo "bilinmeyen komut: $cmd"; exit 1 ;;
esac
