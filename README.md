# DashKits — API Laravel 13

## Connexion par e-mail et mot de passe

Sur une installation existante créée dans server, depuis la racine du clone hors de la racine publique, lancer :

```bash
git pull --ff-only
bash activate-login.sh
```

Le script sauvegarde puis remplace routes/dashkits.php et config/cors.php dans le dossier Laravel. Vérifier les éventuelles personnalisations avant utilisation. Pour une autre installation, passer le chemin absolu du dossier contenant artisan à activate-login.sh.

Sur une installation neuve incluant déjà ces routes, dans le dossier Laravel, exécuter `php artisan dashkits:password adresse@example.org` avec l’adresse existante. Choisir un mot de passe de 12 caractères minimum, 72 octets maximum. Le changement révoque les sessions obtenues par mot de passe et conserve les anciens jetons manuels. Ne pas mettre les routes en cache avec cette version, la commande est enregistrée dans le fichier de routes.

Le client appelle POST /api/dashkits/auth/login, GET /api/dashkits/auth/me et POST /api/dashkits/auth/logout. La durée maximale est de 12 heures ou 30 jours. Le mode local conserve l’ancien accès manuel par jeton.

## Client mobile Netlify

Le client https://dashkitmobile.netlify.app utilise un jeton Sanctum pour GET et PUT sur /api/dashkits. Les nouvelles installations incluent config/cors.php.

Sur une installation existante créée par install.sh, après git pull, comparer les éventuelles règles CORS personnalisées avant de copier config/cors.php vers server/config/cors.php puis exécuter `cd server && php artisan config:cache`. Pour une installation depuis l’archive, utiliser le dossier contenant artisan. Conserver le .env et la base.

## Alwaysdata depuis Git — installation neuve

Avec Bash, PHP 8.4, Composer 2 et une base MySQL vide, lancer à la racine du clone hors du dossier web public.

```bash
bash install.sh --alwaysdata
```

Le script installe Laravel et ses dépendances dans server. Valider l’adresse proposée https://dashkits.yonkou.info avec Entrée, puis saisir les paramètres MySQL et l’e-mail. Conserver le jeton affiché pour DashKitMobile. Dans Web > Sites, pointer la racine de ce site uniquement vers `server/public` à l’intérieur du clone, en PHP 8.4 avec HTTPS. Le point de synchronisation est https://dashkits.yonkou.info/api/dashkits.

Le script refuse d’écraser un dossier server existant. Si la configuration MySQL a été interrompue avant la création de server/.env, reprendre avec `bash server/alwaysdata.sh` après avoir vérifié que la base est vide. Une installation existante doit conserver sa clé, sa configuration et ses données. Le dossier server est ignoré par Git, un pull seul ne met pas à jour les fichiers copiés.

## Autre méthode sur Alwaysdata — installation depuis l’archive

1. Créer une base MySQL vide et un utilisateur dédié à cette base. Relever les paramètres dans Bases de données > MySQL.
2. Dans Actions > Alwaysdata, télécharger l’artefact DashKits-Alwaysdata d’une exécution réussie. Décompresser le ZIP localement. Transférer dashkits.tar.gz par SFTP dans le dossier personnel, hors de tout répertoire publié.
3. En SSH avec PHP 8.4, lancer le bloc suivant. Utiliser un nouveau dossier privé, jamais un dossier déjà publié.

```bash
mkdir "$HOME/dashkits" && cd "$HOME/dashkits" && tar -xzf "$HOME/dashkits.tar.gz" && bash alwaysdata.sh
```

4. Saisir l’adresse HTTPS, les informations MySQL et l’adresse e-mail. Conserver le jeton affiché dans un gestionnaire de mots de passe.
5. Dans Web > Sites, ajouter un site PHP 8.4 sur une adresse libre, activer HTTPS et faire pointer la racine vers le dossier dashkits/public du compte. Ne jamais publier le dossier parent.
6. Vérifier /up et le refus HTTP 401 de /api/dashkits sans jeton avec Accept: application/json. Dans DashKitMobile, choisir Synchro puis saisir l’URL terminée par /api/dashkits et le jeton.

L’archive contient les dépendances PHP. La clé de l’application est générée localement à l’installation. Conserver une sauvegarde de la base et du .env. Ce script ne met pas à jour une installation existante.

## Première installation hors Alwaysdata

Utiliser un répertoire neuf, PHP 8.4 avec SQLite, Composer 2 et Bash. Le script installe une application Laravel dans server avec sa propre base SQLite. Ne pas supprimer ce dossier lors des mises à jour.

```bash
bash install.sh
cd server
php artisan dashkits:token utilisateur@example.org
```

Cette commande crée le compte si nécessaire et affiche une seule fois le jeton personnel. Utiliser une adresse réelle par compte et conserver le jeton séparément du dépôt. Pour un essai local uniquement, lancer `php artisan serve`.

## Mise en service

Configurer server/.env avec APP_ENV=production, APP_DEBUG=false et APP_URL en HTTPS. Préserver APP_KEY. Pointer le serveur web uniquement vers server/public, donner au processus PHP accès en écriture aux dossiers storage, bootstrap/cache et à la base SQLite. Sauvegarder la base et le fichier .env. Pour MySQL, configurer la connexion avant de relancer les migrations et de créer le jeton.

Dans DashKitMobile, sélectionner Synchro et fournir l’URL complète https://votre-domaine/api/dashkits et le jeton. Envoyer le premier inventaire puis récupérer la sauvegarde sur les autres appareils. Le compte partage un inventaire et son historique. L’API GET renvoie 404 avant la première sauvegarde. PUT attend version, data.kits et data.log. Un conflit de version renvoie 409. Exporter la copie locale avant de récupérer la version distante.

## Intégration avec un projet existant

Avec Sanctum et les routes API activées, copier la migration et routes/dashkits.php et ajouter dans routes/api.php la ligne suivante.

```php
require __DIR__.'/dashkits.php';
```

Lancer les migrations et vérifier que le modèle User utilise Laravel\\Sanctum\\HasApiTokens.
