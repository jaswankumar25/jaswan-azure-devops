# Jaswan Azure DevOps – Notes Management API

### Cloud Computing & DevOps Engineering Project

A Flask-based REST API containerized using Docker, deployed on Microsoft Azure Container Apps, and automated using Terraform and GitHub Actions CI/CD.

---

## 1. Project Overview

This project demonstrates the development, containerization, infrastructure provisioning, and automated deployment of a Notes Management REST API using Microsoft Azure and modern DevOps tools.

The application provides REST API endpoints to create, retrieve, and delete notes. It is containerized using Docker and deployed to Azure Container Apps.

Terraform is used for Infrastructure as Code (IaC), while GitHub Actions automates application testing, Docker image building, pushing images to Azure Container Registry, and deploying updates to Azure Container Apps.

## 2. Project Objectives

- Develop a REST API using Python Flask.
- Containerize the application using Docker.
- Provision Azure infrastructure using Terraform.
- Store Docker images in Azure Container Registry.
- Deploy the application using Azure Container Apps.
- Implement automated testing using Pytest.
- Build a CI/CD pipeline using GitHub Actions.
- Configure passwordless Azure authentication using OpenID Connect (OIDC).

## 3. Technologies Used

| Category | Technologies |
|---|---|
| Programming Language | Python 3.11 |
| Backend Framework | Flask |
| Containerization | Docker |
| Infrastructure as Code | Terraform |
| Cloud Platform | Microsoft Azure |
| Container Registry | Azure Container Registry (ACR) |
| Container Hosting | Azure Container Apps |
| Identity Management | Azure Managed Identity |
| Authentication | OpenID Connect (OIDC) |
| CI/CD | GitHub Actions |
| Automated Testing | Pytest |
| Version Control | Git and GitHub |
| Monitoring | Azure Log Analytics |

## 4. System Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions]
    C --> D[Install Dependencies]
    D --> E[Run Pytest]
    E -->|Tests Passed| F[Azure Login using OIDC]
    F --> G[Build Docker Image]
    G --> H[Azure Container Registry]
    H --> I[Azure Container Apps]
    I --> J[Flask Notes API]
    J --> K[REST API Endpoints]
    
    L[Terraform] --> M[Azure Infrastructure]
    M --> H
    M --> I
    M --> N[Log Analytics Workspace]
```

## 5. Project Structure

```text
jaswan-azure-devops/
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── terraform/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── .terraform.lock.hcl
│
├── tests/
│   └── test_app.py
│
├── app.py
├── requirements.txt
├── Dockerfile
├── .dockerignore
├── .gitignore
└── README.md
```

## 6. Application Features

The Flask application provides the following functionalities:

- Health check endpoint.
- Retrieve all notes.
- Create a new note.
- Delete an existing note.
- Input validation for empty notes.
- JSON-based API responses.

**Note:** Notes are currently stored in an in-memory Python list. They are not persisted across application restarts.

## 7. API Documentation

Base URL:

```text
https://ca-jaswan-notes-api.proudsky-c732dcc3.indonesiacentral.azurecontainerapps.io
```

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Check application health |
| GET | `/notes` | Retrieve all notes |
| POST | `/notes` | Create a new note |
| DELETE | `/notes/<note_id>` | Delete a note |

### Health Check

Request:

```http
GET /health
```

Response:

```json
{
  "status": "ok"
}
```

### Retrieve Notes

Request:

```http
GET /notes
```

### Create a Note

Request:

```http
POST /notes
Content-Type: application/json
```

Request Body:

```json
{
  "text": "Learning Azure DevOps"
}
```

Successful Response (201):

```json
{
  "id": 1,
  "text": "Learning Azure DevOps"
}
```

### Delete a Note

Request:

```http
DELETE /notes/1
```

Successful Response:

```json
{
  "message": "Note deleted successfully"
}
```

## 8. Docker Implementation

The application is containerized using a Dockerfile based on the official Python 3.11 slim image.

Build the Docker image:

```bash
docker build -t jaswan-notes-api:v1 .
```

Run the container:

```bash
docker run -d -p 5000:5000 jaswan-notes-api:v1
```

Test the application:

```bash
curl http://localhost:5000/health
```

## 9. Infrastructure as Code – Terraform

Terraform is used to provision and manage Azure infrastructure.

### Azure Resources Provisioned

1. Azure Resource Group.
2. Azure Container Registry.
3. Log Analytics Workspace.
4. Azure Container Apps Environment.
5. User Assigned Managed Identity.
6. Azure RBAC role assignment for ACR image pulling.
7. Azure Container App.

### Terraform Providers

- AzureRM Provider
- Docker Provider
- Random Provider

### Infrastructure Configuration

| Configuration | Value |
|---|---|
| Project Name | jaswan-notes-api |
| Resource Group Region | Central India |
| Resource Region | Indonesia Central |
| Container Port | 5000 |
| ACR SKU | Basic |
| Container CPU | 0.25 vCPU |
| Container Memory | 0.5 GiB |
| Minimum Replicas | 0 |
| Maximum Replicas | 2 |

### Terraform Commands

Initialize Terraform:

```bash
cd terraform
terraform init
```

Validate configuration:

```bash
terraform validate
```

Review infrastructure changes:

```bash
terraform plan
```

Apply infrastructure configuration:

```bash
terraform apply
```

## 10. Azure Deployment

The application is deployed using Azure Container Apps.

### Azure Services Used

- Azure Resource Group for resource organization.
- Azure Container Registry for Docker image storage.
- Azure Container Apps for application hosting.
- Azure Managed Identity for secure ACR authentication.
- Azure Log Analytics for log collection.

The Container App uses a user-assigned managed identity with the `AcrPull` permission to retrieve container images from ACR without enabling registry administrator credentials.

Application URL:

[Open Deployed Notes API](https://ca-jaswan-notes-api.proudsky-c732dcc3.indonesiacentral.azurecontainerapps.io)

Health Endpoint:

```text
/health
```

## 11. CI/CD Pipeline – GitHub Actions

A GitHub Actions workflow automates application testing and deployment.

Workflow file:

```text
.github/workflows/deploy.yml
```

### Pipeline Execution

1. Developer pushes code to the `main` branch.
2. GitHub Actions automatically starts the workflow.
3. Repository code is checked out.
4. Python 3.11 environment is configured.
5. Application dependencies are installed.
6. Pytest executes automated API tests.
7. GitHub authenticates with Azure using OIDC.
8. Docker image is built.
9. Docker image is pushed to Azure Container Registry.
10. Azure Container Apps is updated with the newly built image.

### Authentication

Azure authentication uses OpenID Connect (OIDC).

GitHub Actions obtains a federated identity token and authenticates with Microsoft Entra ID without storing a client secret.

Repository secrets used:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`

### Docker Image Versioning

Each CI/CD execution builds a Docker image tagged with the GitHub commit SHA.

Example:

```text
jaswannotesnmstmb.azurecr.io/jaswan-notes-api:<commit-sha>
```

This provides traceability between source code commits and deployed container images.

## 12. Automated Testing

Pytest is used to validate the Flask REST API.

Five automated test cases are implemented:

| Test Case | Description |
|---|---|
| Health Test | Checks application health |
| Get Notes Test | Checks note retrieval |
| Create Note Test | Checks note creation |
| Delete Note Test | Checks note deletion |
| Empty Note Test | Validates empty input rejection |

Run the tests locally:

```bash
python -m pytest -v
```

**Latest test result: 5 passed.**

The CI/CD pipeline proceeds to Docker image building and deployment only when the tests pass.

## 13. Local Setup and Execution

Clone the repository:

```bash
git clone https://github.com/jaswankumar25/jaswan-azure-devops.git
```

Navigate to the project:

```bash
cd jaswan-azure-devops
```

Create a virtual environment:

```bash
python3 -m venv venv
```

Activate the environment:

```bash
source venv/bin/activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Run the Flask application:

```bash
python app.py
```

Access the application:

```text
http://localhost:5000
```

## 14. Project Outcomes

- Developed and tested a Flask REST API.
- Containerized the application using Docker.
- Provisioned cloud infrastructure using Terraform.
- Deployed the application on Azure Container Apps.
- Configured Azure Container Registry integration.
- Implemented secure authentication using OIDC.
- Automated testing and deployment using GitHub Actions.
- Successfully verified the deployed application through its health endpoint.

## 15. Future Enhancements

- Integrate Azure Database services for persistent note storage.
- Implement API authentication and authorization.
- Add additional automated integration tests.
- Improve monitoring and alerting.
- Introduce deployment rollback strategies.
- Implement infrastructure cleanup and cost optimization.

## 16. Author

**Jaswan Kumar K**

B.Tech – Information Technology  
Specialization: Cloud Computing

Project Domain: Cloud Computing & DevOps Engineering

GitHub: [jaswankumar25](https://github.com/jaswankumar25)

---

*Developed as part of the Cloud Computing & DevOps Engineering Internship Program at Novus Solutions.*