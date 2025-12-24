#!/bin/bash

# Script de test de l'API déployée sur Kubernetes

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

echo "=========================================="
echo "   Test de l'API Spring Boot sur K8s"
echo "=========================================="

# Récupération de l'IP de Minikube
MINIKUBE_IP=$(minikube ip 2>/dev/null)

if [ -z "$MINIKUBE_IP" ]; then
    log_error "Impossible de récupérer l'IP de Minikube. Est-il démarré?"
    exit 1
fi

BASE_URL="http://${MINIKUBE_IP}:30080"

echo ""
log_info "URL de base: $BASE_URL"
echo ""

# Test 1: Endpoint /api/hello
echo "Test 1: GET /api/hello"
echo "-----------------------------------"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" "${BASE_URL}/api/hello")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")

if [ "$HTTP_CODE" == "200" ]; then
    log_info "Status: 200 OK"
    echo "Réponse:"
    echo "$BODY" | jq '.' 2>/dev/null || echo "$BODY"
else
    log_error "Status: $HTTP_CODE"
fi

echo ""

# Test 2: Endpoint /api/info
echo "Test 2: GET /api/info"
echo "-----------------------------------"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" "${BASE_URL}/api/info")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")

if [ "$HTTP_CODE" == "200" ]; then
    log_info "Status: 200 OK"
    echo "Réponse:"
    echo "$BODY" | jq '.' 2>/dev/null || echo "$BODY"
else
    log_error "Status: $HTTP_CODE"
fi

echo ""

# Test 3: Health check
echo "Test 3: GET /actuator/health"
echo "-----------------------------------"
RESPONSE=$(curl -s -w "\nHTTP_CODE:%{http_code}" "${BASE_URL}/actuator/health")
HTTP_CODE=$(echo "$RESPONSE" | grep "HTTP_CODE" | cut -d: -f2)
BODY=$(echo "$RESPONSE" | grep -v "HTTP_CODE")

if [ "$HTTP_CODE" == "200" ]; then
    log_info "Status: 200 OK"
    echo "Réponse:"
    echo "$BODY" | jq '.' 2>/dev/null || echo "$BODY"
else
    log_error "Status: $HTTP_CODE"
fi

echo ""

# Test 4: Test de charge léger (10 requêtes)
echo "Test 4: Test de charge (10 requêtes)"
echo "-----------------------------------"
SUCCESS=0
FAILED=0

for i in {1..10}; do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${BASE_URL}/api/hello")
    if [ "$HTTP_CODE" == "200" ]; then
        ((SUCCESS++))
    else
        ((FAILED++))
    fi
    echo -n "."
done

echo ""
log_info "Requêtes réussies: $SUCCESS/10"
if [ "$FAILED" -gt 0 ]; then
    log_warn "Requêtes échouées: $FAILED/10"
fi

echo ""

# Affichage des pods
echo "État des pods:"
echo "-----------------------------------"
kubectl get pods -n lab-k8s -o wide

echo ""
echo "=========================================="
echo "   Tests terminés"
echo "=========================================="