# Docker Deployment Guide

This guide explains how to deploy the Arbeit application using Docker and Ansible.

## Prerequisites

1. **Docker** installed and running
   ```bash
   docker --version
   docker info
   ```

2. **Ansible** installed (version 2.9+)
   ```bash
   pip install ansible
   ```

3. **Ansible Docker collection**
   ```bash
   ansible-galaxy collection install community.docker
   ```

## Quick Deployment

### Option 1: Use the deployment script

```bash
./deploy-docker.sh
```

### Option 2: Run Ansible playbook directly

```bash
ansible-playbook -i ansible/inventory.ini ansible/docker-playbook.yml
```

## What the Playbook Does

1. **Checks Docker installation** - Verifies Docker is installed and running
2. **Creates Docker network** - Creates a bridge network for container communication
3. **Stops existing containers** - Removes any existing containers with the same names
4. **Builds Docker images** - Builds images for both frontend and backend
5. **Starts containers** - Deploys both containers with proper configuration
6. **Health checks** - Waits for both services to be healthy
7. **Displays information** - Shows access URLs and useful commands

## Access the Application

After successful deployment:

- **Frontend**: http://localhost:80
- **Backend API**: http://localhost:9090/api
- **Backend Health**: http://localhost:9090/api/health

## Container Details

### Backend Container
- **Name**: `arbeit-backend`
- **Image**: `arbeit-backend:latest`
- **Port**: 9090 (mapped to host port 9090)
- **Network**: `arbeit-network`
- **Health Check**: `/api/health` endpoint

### Frontend Container
- **Name**: `arbeit-frontend`
- **Image**: `arbeit-frontend:latest`
- **Port**: 80 (mapped to host port 80)
- **Network**: `arbeit-network`
- **Health Check**: Root path `/`

## Useful Commands

### View Logs

```bash
# Backend logs
docker logs arbeit-backend -f

# Frontend logs
docker logs arbeit-frontend -f
```

### Check Container Status

```bash
docker ps
docker ps --filter "name=arbeit"
```

### Stop Containers

```bash
docker stop arbeit-backend arbeit-frontend
```

### Remove Containers

```bash
docker rm arbeit-backend arbeit-frontend
```

### Restart Containers

```bash
docker restart arbeit-backend arbeit-frontend
```

### View Container Details

```bash
docker inspect arbeit-backend
docker inspect arbeit-frontend
```

## Configuration

### Backend Configuration

The backend uses environment variables for configuration:
- `DB_URL`: Database connection URL
- `DB_USERNAME`: Database username
- `DB_PASSWORD`: Database password
- `JAVA_OPTS`: JVM options
- `SERVER_PORT`: Server port (default: 9090)
- `SPRING_PROFILES_ACTIVE`: Spring profile (default: production)

To modify, edit the `env` section in `ansible/docker-playbook.yml`.

### Frontend Configuration

The frontend uses:
- `NEXT_PUBLIC_BACKEND_URL`: Set to `/api` at build time (nginx proxies to backend)

The nginx configuration proxies `/api/*` requests to the backend container.

## Troubleshooting

### Containers not starting

```bash
# Check container logs
docker logs arbeit-backend
docker logs arbeit-frontend

# Check container status
docker ps -a

# Check Docker network
docker network ls
docker network inspect arbeit-network
```

### Port conflicts

If ports 80 or 9090 are already in use:

1. Edit `ansible/docker-playbook.yml`
2. Change `backend_port` or `frontend_port` variables
3. Re-run the playbook

### Rebuild images

To force rebuild of images:

```bash
# Remove existing images
docker rmi arbeit-backend:latest arbeit-frontend:latest

# Re-run deployment
./deploy-docker.sh
```

### Database connection issues

Verify the database connection settings in the playbook:
- Check `DB_URL` is correct
- Verify `DB_USERNAME` and `DB_PASSWORD`
- Ensure the database is accessible from your network

### Frontend can't reach backend

The frontend uses nginx to proxy requests. Verify:
1. Both containers are on the same network (`arbeit-network`)
2. Nginx configuration is correct (should proxy to `arbeit-backend:9090`)
3. Backend container is running and healthy

## Cleanup

To completely remove the deployment:

```bash
# Stop and remove containers
docker stop arbeit-backend arbeit-frontend
docker rm arbeit-backend arbeit-frontend

# Remove network
docker network rm arbeit-network

# Remove images (optional)
docker rmi arbeit-backend:latest arbeit-frontend:latest
```

## Architecture

```
┌─────────────────┐
│   Browser       │
└────────┬────────┘
         │
         │ http://localhost:80
         │
┌────────▼─────────────────────────┐
│  Frontend Container (Nginx)     │
│  Port: 80                       │
└────────┬─────────────────────────┘
         │
         │ /api/* → proxy
         │
┌────────▼─────────────────────────┐
│  Backend Container (Spring)     │
│  Port: 9090                     │
└────────┬─────────────────────────┘
         │
         │ JDBC
         │
┌────────▼─────────────────────────┐
│  MySQL Database (AWS RDS)       │
└──────────────────────────────────┘
```

## Notes

- Containers are configured with `restart: unless-stopped` for automatic restart
- Health checks are configured for both containers
- The frontend uses nginx to proxy API requests, so the frontend code uses relative URLs (`/api`)
- Both containers are on the same Docker network for internal communication

