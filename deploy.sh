#!/bin/bash

# Deployment script for Arbeit application to Minikube

set -e

echo "=========================================="
echo "Arbeit Minikube Deployment Script"
echo "=========================================="
echo ""

# Check if minikube is running
echo "Checking minikube status..."
if ! minikube status > /dev/null 2>&1; then
    echo "Error: Minikube is not running!"
    echo "Please start minikube with: minikube start"
    exit 1
fi

echo "✓ Minikube is running"
echo ""

# Check if ansible is installed
if ! command -v ansible-playbook &> /dev/null; then
    echo "Error: Ansible is not installed!"
    echo "Please install ansible:"
    echo "  pip install ansible kubernetes"
    echo "  ansible-galaxy collection install kubernetes.core"
    exit 1
fi

echo "✓ Ansible is installed"
echo ""

# Check if kubernetes collection is installed
if ! ansible-galaxy collection list | grep -q kubernetes.core; then
    echo "Installing kubernetes.core collection..."
    ansible-galaxy collection install kubernetes.core
fi

echo "✓ Kubernetes collection is available"
echo ""

# Run the playbook
echo "Starting deployment..."
echo ""

cd "$(dirname "$0")"
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml

echo ""
echo "=========================================="
echo "Deployment completed!"
echo "=========================================="
echo ""
echo "To access the application:"
MINIKUBE_IP=$(minikube ip)
echo "  Frontend: http://${MINIKUBE_IP}:30080"
echo "  Backend API: http://${MINIKUBE_IP}:30090/api"
echo ""
echo "To check status:"
echo "  kubectl get pods"
echo "  kubectl get services"
echo ""

