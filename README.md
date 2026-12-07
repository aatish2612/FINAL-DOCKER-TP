# Epreuve Finale Docker - Architecture Laravel (2 Nginx, 2 PHP-FPM, 1 MySQL & Mailpit)

Projet realise dans le cadre du module Conteneurisation - De zero a Docker Compose (3IW - ESGI).

## 1. Architecture de la stack (6 services)
- **nginx1 & nginx2 (nginx:1.27-alpine) :** Deux serveurs web frontaux sur les ports **8081** et **8082**, transmettant les requetes PHP via FastCGI a php1:9000 et php2:9000 et injectant APP_SERVER_NAME (Serveur 1 vs Serveur 2).
- **php1 & php2 (Image personnalisee ./Dockerfile) :** Deux conteneurs PHP 8.3 FPM executant le meme code source Laravel monte via volume.
- **db (mysql:8.0) :** Base de donnees unique partagee par php1 et php2 avec persistance via le volume nomme db-data et healthcheck.
- **mailpit (axllent/mailpit:v1.21 - Bonus) :** Serveur SMTP local (port 1025) avec interface web sur **8025** pour intercepter les e-mails envoyes par Laravel.

## 2. Choix techniques et bonnes pratiques
- **Dockerfile optimise :** Base legere versionnee (php:8.3-fpm-alpine), extensions PHP installees en une seule couche --no-cache, copie multi-etapes de Composer (COPY --from=composer:2), copie de composer.json et package.json avant COPY . . pour preserver le cache, et forme exec pour ENTRYPOINT et CMD (PID 1).
- **Automatisation (docker/entrypoint.sh) :** Execute composer install, npm install && npm run build, php artisan key:generate --force, attend la disponibilite TCP de db:3306, puis lance php artisan migrate:fresh --seed --force uniquement sur php1 (RUN_MIGRATIONS=true).
- **Isolation reseau :** Communication uniquement par nom de service (db, php1, php2, mailpit) sur les reseaux frontend et backend.

## 3. Lancement et verification
```bash
git clone <URL_DU_DEPOT_GITHUB>
cd FINAL-DOCKER-TP
docker compose up -d --build
```
- **Serveur 1 :** http://localhost:8081
- **Serveur 2 :** http://localhost:8082
- **Mailpit (Bonus) :** http://localhost:8025

Verification des utilisateurs en base :
```bash
docker compose exec db mysql -u laravel -psecret laravel -e "SELECT id, name, email FROM users;"
```
