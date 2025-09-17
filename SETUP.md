# Configuration Setup Guide

Ce projet a été rendu générique et nécessite une configuration personnalisée pour fonctionner dans votre environnement.

## Variables à configurer avant utilisation

### 1. Configuration Git
- Modifiez l'URL du repository dans `.git/config` ligne 7 :
  ```
  url = https://github.com/YOUR_USERNAME/mongo-restapi.git
  ```

### 2. Configuration Docker (.env files)
Modifiez les fichiers suivants avec vos propres URLs et configurations :

#### docker/.env
- `PRIVATE_DOCKER_REPO_URL` : URL de votre registry Docker privé
- `SONARQUBE_URL` : URL de votre serveur SonarQube
- `SONAR_LOGIN_TOKEN` : Token d'authentification SonarQube

### 3. Configuration des hosts
Modifiez le fichier `/etc/hosts` avec votre domaine local :
```bash
127.0.0.1  YOUR_LOCAL_DOMAIN
```

### 4. Configuration Nexus (si utilisé)
Créez le fichier `~/.composer/auth.json` avec vos credentials :
```json
{
    "http-basic": {
        "YOUR_NEXUS_REPO_URL": {
            "username": "VOTRE_USERNAME",
            "password": "VOTRE_PASSWORD"
        }
    }
}
```

### 5. Variables d'environnement à remplacer
Recherchez et remplacez les placeholders suivants dans tout le projet :
- `YOUR_LOCAL_DOMAIN` : Votre domaine de développement local
- `YOUR_NEXUS_REPO_URL` : URL de votre repository Nexus
- `YOUR_JENKINS_URL` : URL de votre serveur Jenkins/CI-CD
- `YOUR_SONARQUBE_SERVER_URL` : URL de votre serveur SonarQube
- `YOUR_PRIVATE_DOCKER_REGISTRY_URL` : URL de votre registry Docker

## Démarrage rapide

1. Clonez ce repository
2. Configurez les variables mentionnées ci-dessus
3. Créez les fichiers de configuration locale :
   ```bash
   cp docker/.env.local.dist docker/.env.local
   cp project-data/app/.env.local.dist project-data/app/.env.local
   ```
4. Démarrez l'application :
   ```bash
   make app-build-start
   ```

## Structure du projet

- `/docker/` : Configuration Docker et infrastructure
- `/project-data/app/` : Code source de l'application Symfony
- `/project-data/db/` : Fichiers de base de données
- `Makefile` : Commandes pour gérer l'application

## Commandes utiles

- `make help` : Affiche toutes les commandes disponibles
- `make app-build-start` : Build et démarre l'application
- `make app-restart` : Redémarre l'application
- `make app-logs` : Affiche les logs de l'application

Pour plus d'informations, consultez le README.md principal.