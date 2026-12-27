#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
umask 077
if [[ -e .env ]]; then echo "Installation déjà configurée. Aucun changement."; exit 1; fi
php -r 'require "vendor/autoload.php"; if (!extension_loaded("pdo_mysql")) exit(1);'
read -rp 'Adresse HTTPS [https://dashkits.yonkou.info] : ' url
url=${url:-https://dashkits.yonkou.info}
[[ "$url" =~ ^https://[a-zA-Z0-9.-]+$ ]] || exit 1
read -rp 'Hôte MySQL : ' host
read -rp 'Base MySQL dédiée et vide : ' db
read -rp 'Utilisateur MySQL : ' user
read -rsp 'Mot de passe MySQL : ' password
echo
read -rp 'Adresse e-mail du titulaire du kit : ' email
[[ -n "$password" && -n "$db" && -n "$user" && -n "$host" ]] || exit 1
export url host db user password email
php <<'PHP'
<?php
if (!filter_var(getenv('email'), FILTER_VALIDATE_EMAIL)) exit(1);
$pdo = new PDO('mysql:host='.getenv('host').';dbname='.getenv('db'), getenv('user'), getenv('password'));
if ($pdo->query('SHOW TABLES')->fetchColumn() !== false) throw new Exception('Base non vide');
$env = [
 'APP_NAME'=>'DashKits','APP_ENV'=>'production','APP_DEBUG'=>'false',
 'APP_KEY'=>'base64:'.base64_encode(random_bytes(32)), 'APP_URL'=>getenv('url'),
 'DB_CONNECTION'=>'mysql','DB_HOST'=>getenv('host'),'DB_DATABASE'=>getenv('db'),
 'DB_USERNAME'=>getenv('user'),'DB_PASSWORD'=>getenv('password'),
 'SESSION_DRIVER'=>'file','SESSION_SECURE_COOKIE'=>'true','CACHE_STORE'=>'file',
 'QUEUE_CONNECTION'=>'sync','LOG_CHANNEL'=>'daily','LOG_LEVEL'=>'warning'
];
$fp=fopen('.env','x');
foreach ($env as $k=>$v) fwrite($fp, $k.'="'.addcslashes($v, "\\\x22$")."\"\n");
fclose($fp);
PHP
unset password
php artisan migrate --force
php artisan config:cache
echo "Jeton à conserver en lieu sûr pour $url/api/dashkits"
php artisan dashkits:token "$email"
