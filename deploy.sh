#!/bin/bash

# Script de déploiement automatique pour le TP Kubernetes

set -e  # Arrêt en cas d'erreur

echo "=========================================="
echo "   Déploiement Spring Boot sur K8s"
echo "=========================================="

# Couleurs pour l'affichage
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Étape 1: Vérification des prérequis
log_info "Vérification des prérequis..."

if ! command -v java &> /dev/null; then
    log_error "Java n'est pas installé"
    exit 1
fi

if ! command -v mvn &> /dev/null; then
    log_error "Maven n'est pas installé"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    log_error "Docker n'est pas installé"
    exit 1
fi

if ! command -v kubectl &> /dev/null; then
    log_error "kubectl n'est pas installé"
    exit 1
fi

if ! command -v minikube &> /dev/null; then
    log_error "Minikube n'est pas installé"
    exit 1
fi

log_info "Tous les prérequis sont installés ✓"

# Étape 2: Démarrage de Minikube (si nécessaire)
log_info "Vérification du statut de Minikube..."
if ! minikube status &> /dev/null; then
    log_warn "Minikube n'est pas démarré. Démarrage en cours..."
    minikube start
else
    log_info "Minikube est déjà démarré ✓"
fi

# Étape 3: Compilation du projet
log_info "Compilation du projet avec Maven..."
mvn clean package -DskipTests
log_info "Compilation terminée ✓"

# Étape 4: Configuration de l'environnement Docker de Minikube
log_info "Configuration de l'environnement Docker de Minikube..."
eval $(minikube docker-env)

# Étape 5: Construction de l'image Docker
log_info "Construction de l'image Docker demo-k8s:1.0.0..."
docker build -t demo-k8s:1.0.0 .
log_info "Image Docker créée ✓"

# Étape 6: Création du namespace
log_info "Création du namespace lab-k8s..."
kubectl apply -f k8s-namespace.yaml
log_info "Namespace créé ✓"

# Étape 7: Création de la ConfigMap
log_info "Création de la ConfigMap..."
kubectl apply -f k8s-configmap.yaml
log_info "ConfigMap créée ✓"

# Étape 8: Déploiement de l'application
log_info "Déploiement de l'application..."
kubectl apply -f k8s-deployment.yaml
log_info "Deployment créé ✓"

# Étape 9: Création du Service
log_info "Création du Service NodePort..."
kubectl apply -f k8s-service.yaml
log_info "Service créé ✓"

# Étape 10: Attente du démarrage des pods
log_info "Attente du démarrage des pods..."
kubectl wait --for=condition=ready pod -l app=demo-k8s -n lab-k8s --timeout=120s

# Étape 11: Affichage des informations
echo ""
echo "=========================================="
echo "   Déploiement terminé avec succès!"
echo "=========================================="
echo ""

log_info "Ressources déployées:"
kubectl get all -n lab-k8s

echo ""
log_info "URL d'accès à l'application:"
MINIKUBE_IP=$(minikube ip)
echo "  → http://${MINIKUBE_IP}:30080/api/hello"
echo "  → http://${MINIKUBE_IP}:30080/api/info"
echo "  → http://${MINIKUBE_IP}:30080/actuator/health"

echo ""
log_info "Commandes utiles:"
echo "  → Voir les pods:      kubectl get pods -n lab-k8s"
echo "  → Voir les logs:      kubectl logs -l app=demo-k8s -n lab-k8s"
echo "  → Décrire le dépl.:   kubectl describe deployment demo-k8s-deployment -n lab-k8s"
echo "  → Tester l'API:       curl http://${MINIKUBE_IP}:30080/api/hello"

echo ""
log_info "Pour nettoyer:"
echo "  → ./cleanup.sh"