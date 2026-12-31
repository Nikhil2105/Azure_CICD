# Python Flask -> GitHub -> Azure DevOps -> Docker -> ACR -> AKS

## Start in VS Code
1. Extract ZIP and open `flask-azure-cicd` folder in VS Code.
2. Open terminal and run `python -m venv .venv`, activate it, and run `pip install -r requirements.txt`.
3. Run `python -m pytest -v` and `python app.py`. Visit http://localhost:5000/health.
4. Optionally run `docker build -t flask-app:local .` and `docker run --rm -p 5000:5000 flask-app:local`.

## Push to GitHub
Create an empty GitHub repository `flask-azure-cicd` (without initializing README). From the VS Code terminal:
```bash
git init
git add .
git commit -m "Initial Flask Azure CI/CD POC"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/flask-azure-cicd.git
git push -u origin main
```
GitHub Actions runs tests and builds Docker without an Azure subscription.

## Azure setup (requires active subscription)
1. Install current Azure CLI and sign in using `az login` (or `az login --use-device-code`).
2. Set `AZURE_SUBSCRIPTION_ID` and a **globally unique** `ACR_NAME`. Optionally set `RESOURCE_GROUP`, `LOCATION`, and `AKS_NAME` (defaults: `rg-flask-devops-poc`, `centralindia`, `aks-flask-poc`).
3. Run `bash scripts/setup-azure.sh`. This creates billable Azure resources. Verify AKS node SKU quota first. ACR attach assumes standard registry RBAC; ABAC-enabled registries need repository reader permissions instead.
4. In Azure DevOps, create a project and an Azure Resource Manager service connection named `azure-sc` using workload identity federation. Grant its identity `AcrPush` on ACR, AKS Cluster User access, and appropriate Kubernetes namespace/cluster deployment permissions. If AKS uses Entra auth, configure kubelogin for the pipeline identity. The pipeline agent must reach the AKS API.
5. Update `acrName` in `azure-pipelines.yml` to your real ACR name. Update `RESOURCE_GROUP` and `AKS_NAME` in the CD pipeline environment if different from defaults.
6. Create Azure DevOps Pipeline -> GitHub -> Existing YAML -> `/azure-pipelines.yml`; authorize service connection and run.
7. Check `kubectl get pods,svc -n flask-app`. Once the LoadBalancer IP appears, browse `http://PUBLIC_IP/`.

## Troubleshooting
- `az login`: authenticate and select a subscription; GitHub alone cannot deploy to Azure.
- `_cffi_backend`: repair/reinstall Azure CLI; avoid mixing system Python packages with Azure CLI Python.
- `ImagePullBackOff`: verify ACR pull permissions and image tag.
- `Forbidden`: grant service connection Kubernetes RBAC and Azure role assignments.
- `CrashLoopBackOff`: `kubectl logs deployment/flask-app -n flask-app`.
- `Pending`: check AKS VM quota and resources.

## Cleanup
Deleting the POC resource group deletes its resources and stops future charges: `az group delete -n rg-flask-devops-poc --yes`. Confirm no other resources are in the group first.
