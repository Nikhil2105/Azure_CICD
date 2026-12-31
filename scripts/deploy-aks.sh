#!/usr/bin/env bash
set -euo pipefail
: "${ACR_NAME:?Set ACR_NAME}"
: "${IMAGE_TAG:?Set IMAGE_TAG}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-flask-devops-poc}"
AKS_NAME="${AKS_NAME:-aks-flask-poc}"
LOGIN_SERVER="$(az acr show -n "$ACR_NAME" --query loginServer -o tsv)"
az aks get-credentials -g "$RESOURCE_GROUP" -n "$AKS_NAME" --overwrite-existing
# Entra-enabled clusters may require kubelogin with workload identity authentication.
kubectl create namespace flask-app --dry-run=client -o yaml | kubectl apply -f -
sed "s|IMAGE_PLACEHOLDER|$LOGIN_SERVER/flask-app:$IMAGE_TAG|g" kubernetes/deployment.yaml | kubectl apply -f -
kubectl apply -f kubernetes/service.yaml
kubectl rollout status deployment/flask-app -n flask-app --timeout=300s
kubectl get pods,svc -n flask-app
