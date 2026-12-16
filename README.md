# Deploying an app to AKS using Azure DevOps & Azure Cloud Shell

# Prerequisites

1. Access to an Azure Account

2. Access to Azure DevOps and PAT Token

3. Access to a GitHub Account

4. Create an Azure DevOps Organization. Head [here](https://aex.dev.azure.com/) & click the “Create a new organization” button.

5. All of the following commands should be run in Azure Cloud Shell. Access the shell [here](https://shell.azure.com/) from any browser and logging into your Azure account.

You can use the PowerShell screen, but in this walkthrough I use Bash. Type “bash” in the terminal to switch to bash commands.

## Overall Architecture

![Overall Architecture](architecture.png)


* **Azure DevOps & GitHub** are great, easy to use SaaS products - GitHub and Azure Pipelines will help you to achieve your source control and CI/CD needs. The source code is in a Git repository in GitHub (your application, infrastructure, and pipeline code), and your CI/CD pipeline is an Azure YAML Pipeline.

* **Azure Container Registry (ACR)** is an Azure-native container registry, much like Docker Hub but it’s Azure’s container registry solution, so it integrates with other Azure resources and uses Azure Active Directory for added security. The Azure Pipeline in this demo is building and pushing the Docker image to the ACR (a new version of the image is created on every successful run of the pipeline execution).

* **Azure Kubernetes Service (AKS)** is a serverless, managed container orchestration service. AKS runs directly on Azure as a PaaS service and provides you with a Kubernetes environment to deploy and manage your containerized Docker application. This managed Kubernetes environment is what runs your Kubernetes resources in this demo.

* **Azure Active Directory** is the built-in Azure identity management solution. In this demo, it is important for you because you need a Service Principal (an identity based on an Azure AD App Registration). This Service Principal is used to create a secure, identity-based authenticated connection (a Service Connection to the Azure Resource Manager) so you can deploy the resources with the correct permissions to the correct Azure Subscription.

## Initial Setup

* Add the Azure DevOps extension to your cloud shell session:

```bash
az extension add --name azure-devops
```

* Add context for your shell to reference your DevOps organization:

```bash
az devops configure --defaults organization=https://dev.azure.com/insertorgnamehere/
```

* Set the **AZURE\_DEVOPS\_EXT\_PAT** environment variable at the process level. Now run any command without having to sign in explicitly:

```bash
export AZURE_DEVOPS_EXT_PAT=insertyourpattokenhere
```

* Create a new Azure DevOps project:

```bash
az devops project create --name k8s-project
```

* Set the default project to work with:

```bash
az devops configure --defaults project=k8s-project
```

## Deploying the Infrastructure

* Create a resource group to logically organize the Azure resources you will be creating:

```bash
az group create --location westeurope --resource-group my-aks-rg
```

* Create a service principal. Your AKS cluster will use this service principal to access the Azure Container Registry and pull container images.

**IMPORTANT: Copy the output of the following command, you will need it later:**

```bash
az ad sp create-for-rbac --skip-assignment
```

* Create an AKS cluster to deploy your app into (this is where you use the output from the previous command)

**IMPORTANT: Sometimes you will get an error like "400 Client Error: Bad Request for url" - It is a known issue & re-running the command again usually works:**

### [az role assignment create fails in Cloud Shell: 400 Client Error: Bad Request for url: http://localhost:50342/oauth2/token #9345](https://github.com/Azure/azure-cli/issues/9345)

```bash
az aks create -g my-aks-rg -n myakscluster -c 1 --generate-ssh-keys --service-principal "insertappidhere" --client-secret "insertpasswordhere"
```

* Create an Azure Container Registry (ACR). This will be the repository for our containers used in AKS:

```bash
az acr create -g my-aks-rg -n topnuchacr --sku Basic
```

* To allow AKS to pull images from ACR, we must set our Azure RBAC permissions for the service principal:

```bash
ACR_ID=$(az acr show --name topnuchacr --resource-group my-aks-rg --query "id" --output tsv)

CLIENT_ID=$(az aks show -g my-aks-rg -n myakscluster --query "servicePrincipalProfile.clientId" --output tsv)

az role assignment create --assignee $CLIENT_ID --role acrpull --scope $ACR_ID
```

## Deploying the Application

* Use the GitHub repository for this project:

### [muyiwadoes](https://github.com/muyiwadoes) / [**aks-app**](https://github.com/muyiwadoes/aks-app)

* Now clone it to the terminal session within cloud shell:

```bash
git clone https://github.com/muyiwadoes/aks-app.git

cd aks-app
```

* Create a pipeline in Azure DevOps:

```bash
# One-time setup: this command creates the Azure DevOps pipeline definition.
# Do not run it if aks-app-pipeline already exists.
# Once created, the existing pipeline reads azure-pipelines.yml and handles
# subsequent builds and deployments when changes reach the main branch.
az pipelines create --name "aks-app-pipeline" 
```

* Configure authenticated repository access in Azure DevOps:

1. Open **Project settings** and select **Service connections**.
2. Select **New service connection**, then choose **GitHub**.
3. Use the **Azure Pipelines GitHub App** authorization option.
4. Authorize the app in GitHub and grant it access to the `muyiwadoes/aks-app` repository.
5. Name the connection `aks-app-github`.
6. Save the connection and authorize its use by the relevant pipeline.

* Configure the additional service connections required by the pipeline:

- Create a Docker Registry service connection for your Azure Container Registry.
- Create an Azure Resource Manager service connection for your Azure subscription.
- Ensure their names match the corresponding variables in `azure-pipelines.yml`.
- Configure the Azure DevOps environment named `aks-app`.

The `azure-pipelines.yml` file defines the CI/CD workflow. It is included for reference and future use; this walkthrough does not require running the pipeline or deploying the application.

## **CONGRATULATIONS!**

**You have created an Azure DevOps Project! Wait a few minutes for the container to build, push to ACR, then deploy to AKS.**

* Access your AKS cluster by getting the kubeconfig credentials:

```bash
az aks get-credentials --resource-group my-aks-rg --name myakscluster
```

* View the Kubernetes resources your project has created:

```bash
kubectl get all
```


* Copy the service IP address (under “External IP”) and paste into a new browser tab with ":8888" (e.g. 51.137.4.161:8888) on to the end.




## Summary

This project contains a Node.js application, Docker configuration, Kubernetes manifests, and an Azure Pipelines YAML definition for building and deploying the application to Azure Kubernetes Service.

**IMPORTANT: Head back over to your forked repo and check out the file "azure-pipelines.yml". The pipeline definition uses the `main` branch as its trigger.**

The application and infrastructure configuration can be reviewed in the project files.

## 🛠️ Author & Community

This project was crafted by **[Ghost](https://github.com/ghostinthewires)** with updated contribution from **[Muyiwadoes](https://github.com/muyiwadoes)** .

📧 **Connect with me:**

- **GitHub**: [@Muyiwadoes](https://github.com/muyiwadoes)
- **Portfolio**: [Topnuch](https://personal-portfolio-topnuch.vercel.app)
- **Telegram**: [Muyiwa](https://t.me/muyiwa-idowu)

---

## ⭐ Support the Project

If you found this helpful, consider **starring** ⭐ the repository and sharing it with your network! 🚀

