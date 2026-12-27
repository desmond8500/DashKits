# DashKits — API Laravel 13

Module de synchronisation à intégrer dans une application Laravel avec Sanctum. Les fichiers sont fournis dans les dossiers routes et database/migrations.

À la fin de routes/api.php ajouter la ligne suivante.

    require __DIR__.'/dashkits.php';

Lancer php artisan migrate puis php artisan route:list --path=dashkits. Utiliser un jeton personnel Sanctum du compte concerné via HTTPS. Configurer CORS pour les origines de confiance du site et de l’application Android (habituellement https://localhost), GET, PUT, OPTIONS et les en-têtes Authorization, Content-Type, Accept. Pour la version web synchronisée, servir le HTML en HTTPS sur le même domaine que Laravel. Ajuster les limites de taille des requêtes aux photos.

Dans Synchro saisir l’URL complète https://votre-domaine/api/dashkits et le jeton. Envoyer depuis le premier appareil puis récupérer sur les autres. Le jeton reste en mémoire pour la session. Un inventaire par compte, synchronisation manuelle de la totalité des données, sans fusion automatique. Une version dépassée provoque un refus HTTP 409. Exporter la copie locale avant de récupérer la version serveur et reporter les changements. L’affectation est un nom libre sans création de compte.