# DashKits — API Laravel 13

## Première installation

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
