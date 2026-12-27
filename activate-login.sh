#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
target=${1:-server}
target=$(cd "$target" && pwd)
test -f "$target/artisan" && test -f "$target/.env" || { echo 'Indique le dossier Laravel contenant artisan et .env'; exit 1; }
grep -q 'dashkits.php' "$target/routes/api.php" || { echo "Vérifier routes/api.php"; exit 1; }
umask 077
backup=$(mktemp -d "$target/storage/dashkits-login.XXXXXX")
echo "Sauvegarde : $backup"
for f in routes/dashkits.php config/cors.php; do
    php -l "$f"
    if [[ -f "$target/$f" ]]; then cp "$target/$f" "$backup/"; fi
    cp "$f" "$target/$f"
done
cd "$target"
php artisan route:clear
php artisan config:cache
php artisan route:list --path=dashkits/auth
read -rp 'E-mail du compte existant : ' email
php artisan dashkits:password "$email"
