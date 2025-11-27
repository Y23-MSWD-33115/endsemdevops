#!/bin/bash

# Docker deployment script for Arbeit application

set -e

echo "=========================================="
echo "Arbeit Docker Deployment Script"
echo "=========================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed!"
    echo "Please install Docker first: https://docs.docker.com/get-docker/"
    exit 1
fi

echo "✓ Docker is installed"
docker --version
echo ""

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "Error: Docker is not running!"
    echo "Please start Docker Desktop or Docker daemon"
    exit 1
fi

echo "✓ Docker is running"
echo ""

# Check if ansible is installed
if ! command -v ansible-playbook &> /dev/null; then
    echo "Error: Ansible is not installed!"
    echo "Please install ansible:"
    echo "  pip install ansible"
    echo "  ansible-galaxy collection install community.docker"
    exit 1
fi

echo "✓ Ansible is installed"
echo ""

# Check if docker collection is installed
if ! ansible-galaxy collection list | grep -q community.docker; then
    echo "Installing community.docker collection..."
    ansible-galaxy collection install community.docker
fi

echo "✓ Docker collection is available"
echo ""

# Run the playbook
echo "Starting deployment..."
echo ""

cd "$(dirname "$0")"
ansible-playbook -i ansible/inventory.ini ansible/docker-playbook.yml

echo ""
echo "=========================================="
echo "Deployment completed!"
echo "=========================================="
echo ""
echo "To access the application:"
echo "  Frontend: http://localhost:80"
echo "  Backend API: http://localhost:9090/api"
echo ""
echo "To check status:"
echo "  docker ps"
echo ""

