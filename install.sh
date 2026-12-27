#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  ""|--alwaysdata) ;;
  *) echo "Usage: bash install.sh [--alwaysdata]"; exit 1 ;;
esac
if [ -e server ]; then echo "Le dossier server existe déjà. Installation annulée."; exit 1; fi
composer create-project laravel/laravel server "^13.0" --no-interaction --prefer-dist
cd server
php artisan install:api --no-interaction
cp ../config/cors.php config/
cp ../routes/dashkits.php routes/
cp ../database/migrations/*create_dashkits_table.php database/migrations/
echo "require __DIR__.'/dashkits.php';" >> routes/api.php
php <<'PHP'
<?php
$file = 'app/Models/User.php';
$s = file_get_contents($file);
if (!str_contains($s, 'HasApiTokens')) {
    $s = preg_replace('/class User extends Authenticatable\s*\{/', "$0\n    use \\Laravel\\Sanctum\\HasApiTokens;", $s, 1, $count);
    if (!$count) throw new Exception('User model incompatible');
    file_put_contents($file, $s);
}
PHP
cat >>routes/console.php <<'PHP'

\Illuminate\Support\Facades\Artisan::command('dashkits:token {email}', function () {
    $email = $this->argument('email');
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $this->error('Adresse invalide');
        return 1;
    }
    $user = \App\Models\User::firstOrCreate(['email' => $email], [
        'name' => 'DashKits',
        'password' => \Illuminate\Support\Facades\Hash::make(\Illuminate\Support\Str::random(64)),
    ]);
    $this->line($user->createToken('DashKitMobile')->plainTextToken);
});
PHP
if [[ "${1:-}" == --alwaysdata ]]; then
    composer install --no-dev --optimize-autoloader --no-interaction
    cp ../alwaysdata.sh .
    # Only the new, isolated Laravel scaffold has been created at this point.
    mv .env .env.initial
    bash alwaysdata.sh
    rm -f .env.initial
else
    php artisan migrate --force
fi
php artisan route:list --path=dashkits
