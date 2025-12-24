# Utilisation d'une image JDK légère
FROM eclipse-temurin:17-jdk-alpine

# Création du répertoire de travail
WORKDIR /app

# Copie du JAR généré par Maven
COPY target/demo-k8s-0.0.1-SNAPSHOT.jar app.jar

# Exposition du port 8080
EXPOSE 8080

# Ajout d'un utilisateur non-root pour la sécurité
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Point d'entrée pour démarrer l'application
ENTRYPOINT ["java", \
            "-Djava.security.egd=file:/dev/./urandom", \
            "-jar", \
            "app.jar"]