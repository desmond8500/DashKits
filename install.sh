#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [ -e server ]; then echo "Le dossier server existe déjà. Installation annulée."; exit 1; fi
composer create-project laravel/laravel server "^13.0" --no-interaction --prefer-dist
cd server
php artisan install:api --no-interaction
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
php artisan migrate --force
php artisan route:list --path=dashkits
