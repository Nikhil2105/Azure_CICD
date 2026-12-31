#!/usr/bin/env bash
set -euo pipefail
: "${ACR_NAME:?Set ACR_NAME}"
: "${IMAGE_TAG:?Set IMAGE_TAG}"
LOGIN_SERVER="$(az acr show -n "$ACR_NAME" --query loginServer -o tsv)"
az acr login -n "$ACR_NAME"
docker build -t "$LOGIN_SERVER/flask-app:$IMAGE_TAG" .
docker push "$LOGIN_SERVER/flask-app:$IMAGE_TAG"
