# Arbeit Application - Minikube Deployment

This repository contains an Ansible playbook and Kubernetes manifests to deploy the Arbeit application (frontend and backend) to Minikube.

## Project Structure

```
.
├── ansible/
│   ├── ansible.cfg          # Ansible configuration
│   ├── inventory.ini        # Ansible inventory
│   └── playbook.yml         # Main deployment playbook
├── k8s/
│   ├── backend-deployment.yaml   # Backend Kubernetes deployment & service
│   ├── frontend-deployment.yaml  # Frontend Kubernetes deployment & service
│   ├── configmap.yaml            # Configuration (DB URL, username)
│   └── secrets.yaml              # Secrets (DB password)
├── backend/                 # Spring Boot backend application
├── frontend/                # Next.js frontend application
├── deploy.sh                # Convenience deployment script
├── DEPLOYMENT.md            # Detailed deployment guide
└── QUICK_START.md           # Quick start guide
```

## What Gets Deployed

### Backend
- **Application**: Spring Boot Java application
- **Port**: 9090 (container), 30090 (NodePort)
- **Replicas**: 2
- **Health Check**: `/api/health`
- **Database**: External MySQL (AWS RDS) - configured via ConfigMap/Secrets

### Frontend
- **Application**: Next.js application served via Nginx
- **Port**: 80 (container), 30080 (NodePort)
- **Replicas**: 2
- **API Proxy**: Nginx proxies `/api/*` requests to backend service

## Key Features

1. **Automated Build**: Docker images are built and loaded into minikube
2. **Health Checks**: Both services have liveness and readiness probes
3. **Resource Limits**: CPU and memory limits configured
4. **Service Discovery**: Frontend connects to backend via Kubernetes service name
5. **API Proxy**: Nginx proxies API requests, so frontend uses relative URLs

## Quick Deployment

```bash
# Make sure minikube is running
minikube start

# Run deployment script
./deploy.sh
```

Or manually:
```bash
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
```

## Access URLs

After deployment:
- **Frontend**: `http://<minikube-ip>:30080`
- **Backend API**: `http://<minikube-ip>:30090/api`
- **Health Check**: `http://<minikube-ip>:30090/api/health`

Get minikube IP:
```bash
minikube ip
```

## Architecture

```
┌─────────────────┐
│   Browser       │
└────────┬────────┘
         │
         │ http://minikube-ip:30080
         │
┌────────▼─────────────────────────┐
│  Frontend Service (NodePort)    │
│  Port: 30080                    │
└────────┬─────────────────────────┘
         │
         │ /api/* → proxy
         │
┌────────▼─────────────────────────┐
│  Backend Service (NodePort)      │
│  Port: 30090                     │
└────────┬─────────────────────────┘
         │
         │ JDBC
         │
┌────────▼─────────────────────────┐
│  MySQL Database (AWS RDS)        │
└──────────────────────────────────┘
```

## Configuration

### Database Configuration

Edit `k8s/configmap.yaml` and `k8s/secrets.yaml` to change database settings.

### Frontend Backend URL

The frontend is configured to use `/api` as the backend URL (relative). Nginx proxies these requests to the backend service. This is set during Docker build in the `.env` file.

## Troubleshooting

See [DEPLOYMENT.md](./DEPLOYMENT.md) for detailed troubleshooting steps.

Common commands:
```bash
# Check pod status
kubectl get pods

# View logs
kubectl logs -l app=arbeit-backend -f
kubectl logs -l app=arbeit-frontend -f

# Describe pods
kubectl describe pod <pod-name>

# Check services
kubectl get services
```

## Requirements

- Minikube installed and running
- kubectl configured
- Docker installed
- Ansible 2.9+
- Python kubernetes library: `pip install kubernetes`
- Ansible kubernetes collection: `ansible-galaxy collection install kubernetes.core`

## Notes

- Images are built locally and loaded into minikube's Docker daemon
- `imagePullPolicy: Never` ensures minikube uses local images
- Frontend uses nginx to proxy API requests to backend
- Backend connects to external MySQL database (AWS RDS)

