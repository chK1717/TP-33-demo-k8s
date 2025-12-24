#!/bin/bash

# Script de nettoyage des ressources Kubernetes

set -e

echo "=========================================="
echo "   Nettoyage des ressources K8s"
echo "=========================================="

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Demander confirmation
read -p "Êtes-vous sûr de vouloir supprimer toutes les ressources du namespace lab-k8s? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_warn "Nettoyage annulé"
    exit 0
fi

log_info "Suppression du Service..."
kubectl delete -f k8s-service.yaml --ignore-not-found=true

log_info "Suppression du Deployment..."
kubectl delete -f k8s-deployment.yaml --ignore-not-found=true

log_info "Suppression de la ConfigMap..."
kubectl delete -f k8s-configmap.yaml --ignore-not-found=true

log_info "Suppression du Namespace..."
kubectl delete -f k8s-namespace.yaml --ignore-not-found=true

echo ""
log_info "Nettoyage terminé ✓"

# Proposer d'arrêter Minikube
read -p "Voulez-vous également arrêter Minikube? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    log_info "Arrêt de Minikube..."
    minikube stop
    log_info "Minikube arrêté ✓"
fi

echo ""
echo "Toutes les ressources ont été supprimées!"