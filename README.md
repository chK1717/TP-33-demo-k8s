# TP 33 : Déploiement Spring Boot sur Kubernetes

## 📋 Vue d'ensemble

Ce TP vous guide dans le déploiement d'une application Spring Boot sur un cluster Kubernetes local (Minikube).

## 🎯 Objectifs

- Conteneuriser une application Spring Boot avec Docker
- Créer des manifests Kubernetes (Deployment, Service, ConfigMap)
- Déployer sur Kubernetes avec Minikube
- Exposer l'API via un Service NodePort
- Tester et observer le fonctionnement

## 📦 Prérequis

Assurez-vous d'avoir installé :

- Java 17 ou 21
- Maven 3.x
- Docker
- Minikube
- kubectl

### Vérification des installations

```bash
java -version
mvn -version
docker --version
minikube version
kubectl version --client
```

## 🏗️ Structure du projet

```
demo-k8s/
├── src/
│   └── main/
│       ├── java/
│       │   └── com/example/demok8s/
│       │       ├── DemoK8sApplication.java
│       │       └── api/
│       │           └── HelloController.java
│       └── resources/
│           └── application.properties
├── pom.xml
├── Dockerfile
├── k8s-namespace.yaml
├── k8s-configmap.yaml
├── k8s-deployment.yaml
├── k8s-service.yaml
├── deploy.sh
├── cleanup.sh
└── test-api.sh
```

## 🚀 Déploiement automatique

### Option 1 : Script de déploiement automatique

```bash
# Rendre le script exécutable
chmod +x deploy.sh

# Lancer le déploiement
./deploy.sh
```

Ce script effectue automatiquement toutes les étapes du déploiement.

### Option 2 : Déploiement manuel étape par étape

#### Étape 1 : Démarrer Minikube

```bash
minikube start
```

#### Étape 2 : Compiler le projet

```bash
mvn clean package -DskipTests
```

#### Étape 3 : Construire l'image Docker

```bash
# Configurer l'environnement Docker de Minikube
eval $(minikube docker-env)

# Construire l'image
docker build -t demo-k8s:1.0.0 .
```

#### Étape 4 : Créer le namespace

```bash
kubectl apply -f k8s-namespace.yaml
kubectl get namespaces
```

#### Étape 5 : Créer la ConfigMap

```bash
kubectl apply -f k8s-configmap.yaml
kubectl get configmap -n lab-k8s
```

#### Étape 6 : Déployer l'application

```bash
kubectl apply -f k8s-deployment.yaml
kubectl get deployments -n lab-k8s
```

#### Étape 7 : Créer le Service

```bash
kubectl apply -f k8s-service.yaml
kubectl get services -n lab-k8s
```

#### Étape 8 : Vérifier les pods

```bash
kubectl get pods -n lab-k8s
kubectl wait --for=condition=ready pod -l app=demo-k8s -n lab-k8s --timeout=120s
```

## 🧪 Tests

### Test automatique

```bash
chmod +x test-api.sh
./test-api.sh
```

### Tests manuels

```bash
# Récupérer l'IP de Minikube
MINIKUBE_IP=$(minikube ip)

# Tester l'endpoint principal
curl http://$MINIKUBE_IP:30080/api/hello

# Tester l'endpoint info
curl http://$MINIKUBE_IP:30080/api/info

# Vérifier le health check
curl http://$MINIKUBE_IP:30080/actuator/health
```

### Réponse attendue pour `/api/hello`

```json
{
  "message": "Hello from ConfigMap in Kubernetes! 🚀",
  "status": "OK",
  "timestamp": "2025-12-23T10:30:45.123",
  "port": "8080",
  "podName": "demo-k8s-deployment-xxxxx"
}
```

## 🔍 Commandes de diagnostic

### Voir les ressources

```bash
# Toutes les ressources du namespace
kubectl get all -n lab-k8s

# Pods en détail
kubectl get pods -n lab-k8s -o wide

# Décrire un pod
kubectl describe pod <pod-name> -n lab-k8s

# Logs d'un pod
kubectl logs <pod-name> -n lab-k8s

# Logs de tous les pods de l'app
kubectl logs -l app=demo-k8s -n lab-k8s --tail=50
```

### Vérifier la ConfigMap

```bash
kubectl get configmap demo-k8s-config -n lab-k8s -o yaml
```

### Accéder à un pod en mode interactif

```bash
kubectl exec -it <pod-name> -n lab-k8s -- /bin/sh
```

### Tester depuis l'intérieur du cluster

```bash
kubectl run curl-pod -n lab-k8s --image=alpine/curl -it --rm -- sh

# Dans le pod
curl http://demo-k8s-service:8080/api/hello
```

## 📊 Surveillance

### Dashboard Kubernetes

```bash
# Lancer le dashboard
minikube dashboard
```

### Voir les événements

```bash
kubectl get events -n lab-k8s --sort-by='.lastTimestamp'
```

### Métriques des ressources

```bash
kubectl top pods -n lab-k8s
kubectl top nodes
```

## 🔄 Mise à jour de l'application

### Modifier le message dans la ConfigMap

```bash
# Éditer la ConfigMap
kubectl edit configmap demo-k8s-config -n lab-k8s

# Ou remplacer le fichier
kubectl apply -f k8s-configmap.yaml

# Redémarrer les pods pour appliquer les changements
kubectl rollout restart deployment demo-k8s-deployment -n lab-k8s
```

### Mettre à jour l'image

```bash
# Reconstruire l'image avec un nouveau tag
eval $(minikube docker-env)
docker build -t demo-k8s:2.0.0 .

# Mettre à jour le deployment
kubectl set image deployment/demo-k8s-deployment \
  demo-k8s-container=demo-k8s:2.0.0 -n lab-k8s

# Vérifier le rollout
kubectl rollout status deployment/demo-k8s-deployment -n lab-k8s
```

### Scaler l'application

```bash
# Augmenter le nombre de replicas
kubectl scale deployment demo-k8s-deployment --replicas=3 -n lab-k8s

# Vérifier
kubectl get pods -n lab-k8s
```

## 🧹 Nettoyage

### Option 1 : Script de nettoyage

```bash
chmod +x cleanup.sh
./cleanup.sh
```

### Option 2 : Nettoyage manuel

```bash
# Supprimer toutes les ressources
kubectl delete -f k8s-service.yaml
kubectl delete -f k8s-deployment.yaml
kubectl delete -f k8s-configmap.yaml
kubectl delete -f k8s-namespace.yaml

# Arrêter Minikube
minikube stop

# (Optionnel) Supprimer complètement le cluster
minikube delete
```

## 🚨 Dépannage

### Les pods ne démarrent pas

```bash
# Vérifier les événements
kubectl describe pod <pod-name> -n lab-k8s

# Vérifier les logs
kubectl logs <pod-name> -n lab-k8s

# Problème courant : ImagePullBackOff
# → Vérifier que l'image est construite dans Docker de Minikube
eval $(minikube docker-env)
docker images | grep demo-k8s
```

### Service inaccessible

```bash
# Vérifier le service
kubectl get svc demo-k8s-service -n lab-k8s

# Vérifier les endpoints
kubectl get endpoints demo-k8s-service -n lab-k8s

# Tester depuis l'intérieur du cluster
kubectl run test-pod --rm -it --image=alpine/curl -- \
  curl http://demo-k8s-service:8080/api/hello
```

### Probes échouent

```bash
# Augmenter les délais dans k8s-deployment.yaml
# Exemple :
# initialDelaySeconds: 30  # au lieu de 15
# periodSeconds: 10        # au lieu de 5
```

## 📚 Points d'extension

### 1. Ajouter un Ingress

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: demo-k8s-ingress
  namespace: lab-k8s
spec:
  rules:
    - host: demo.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: demo-k8s-service
                port:
                  number: 8080
```

### 2. Ajouter des Secrets

```bash
# Créer un secret
kubectl create secret generic db-credentials \
  --from-literal=username=admin \
  --from-literal=password=secret123 \
  -n lab-k8s

# Utiliser dans le Deployment
env:
  - name: DB_USERNAME
    valueFrom:
      secretKeyRef:
        name: db-credentials
        key: username
```

### 3. Ajouter une base de données

- Déployer PostgreSQL ou MySQL dans le cluster
- Configurer un PersistentVolume
- Connecter Spring Boot à la base

### 4. Intégration CI/CD

- GitHub Actions
- GitLab CI
- Jenkins Pipeline

## 📖 Ressources

- [Documentation Spring Boot](https://spring.io/projects/spring-boot)
- [Documentation Kubernetes](https://kubernetes.io/docs/)
- [Documentation Minikube](https://minikube.sigs.k8s.io/docs/)
- [Spring Boot Actuator](https://docs.spring.io/spring-boot/docs/current/reference/html/actuator.html)

## ✅ Checklist de validation

- [ ] Application compile sans erreur
- [ ] Image Docker construite avec succès
- [ ] Pods démarrés et en état `Running`
- [ ] Probes readiness et liveness passent
- [ ] API accessible via NodePort
- [ ] `/api/hello` retourne le message de la ConfigMap
- [ ] `/actuator/health` retourne `UP`
- [ ] Load balancing fonctionne entre les 2 replicas

## 🎓 Conclusion

Félicitations ! Vous avez réussi à :
- Conteneuriser une application Spring Boot
- Créer des manifests Kubernetes
- Déployer sur un cluster local
- Exposer et tester votre application

Vous êtes maintenant prêt à explorer des concepts plus avancés comme les Ingress, les StatefulSets, ou l'intégration avec un service mesh !