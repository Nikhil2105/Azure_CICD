#!/usr/bin/env bash
set -euo pipefail
: "${AZURE_SUBSCRIPTION_ID:?Set AZURE_SUBSCRIPTION_ID}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-flask-devops-poc}"
LOCATION="${LOCATION:-centralindia}"
ACR_NAME="${ACR_NAME:?Set globally unique ACR_NAME}"
AKS_NAME="${AKS_NAME:-aks-flask-poc}"
command -v az >/dev/null || { echo 'Install Azure CLI first'; exit 1; }
az account set --subscription "$AZURE_SUBSCRIPTION_ID"
az account show --output table
az group create -n "$RESOURCE_GROUP" -l "$LOCATION"
if ! az acr show -g "$RESOURCE_GROUP" -n "$ACR_NAME" >/dev/null 2>&1; then
  az acr create -g "$RESOURCE_GROUP" -n "$ACR_NAME" --sku Basic
fi
if ! az aks show -g "$RESOURCE_GROUP" -n "$AKS_NAME" >/dev/null 2>&1; then
  az aks create -g "$RESOURCE_GROUP" -n "$AKS_NAME" --node-count 2 --node-vm-size Standard_B2s --generate-ssh-keys
fi
az aks update -g "$RESOURCE_GROUP" -n "$AKS_NAME" --attach-acr "$ACR_NAME"
echo 'Azure resources ready. Configure Azure DevOps service connection and permissions next.'
