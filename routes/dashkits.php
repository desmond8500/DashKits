<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/dashkits', function (Request $request) {
        $row = DB::table('dashkits')->where('owner', $request->user()->getAuthIdentifier())->first();
        abort_unless($row, 404);
        return response()->json(['version' => (int) $row->version, 'data' => json_decode($row->payload, true)], 200, ['Cache-Control' => 'no-store']);
    });

    Route::put('/dashkits', function (Request $request) {
        $input = $request->validate([
            'version' => 'required|integer|min:0',
            'data' => 'required|array:kits,log',
            'data.kits' => 'present|array',
            'data.kits.*.n' => 'required|string',
            'data.kits.*.items' => 'present|array',
            'data.kits.*.items.*.q' => 'required|integer|min:0',
            'data.kits.*.items.*.p' => 'required|integer|min:0',
            'data.log' => 'present|array',
        ]);
        $owner = (string) $request->user()->getAuthIdentifier();
        $v = (int) $input['version'];
        $values = ['version' => $v + 1, 'payload' => json_encode($input['data'], JSON_THROW_ON_ERROR)];
        $written = $v === 0
            ? DB::table('dashkits')->insertOrIgnore(['owner' => $owner] + $values)
            : DB::table('dashkits')->where('owner', $owner)->where('version', $v)->update($values);
        abort_unless($written === 1, 409);
        return response()->json(['version' => $v + 1]);
    });
});

Route::prefix('dashkits/auth')->group(function () {
    Route::post('login', function (Request $request) {
        $input = $request->validate([
            'email' => 'required|string|email|max:254',
            'password' => 'required|string|max:512',
            'remember' => 'sometimes|boolean',
        ]);
        if (!\Illuminate\Support\Facades\Auth::guard('web')->once([
            'email' => $input['email'], 'password' => $input['password'],
        ])) {
            return response()->json(['message' => 'Identifiants incorrects.'], 401);
        }
        $user = \Illuminate\Support\Facades\Auth::guard('web')->user();
        $expires = $request->boolean('remember') ? now()->addDays(30) : now()->addHours(12);
        return response()->json([
            'token' => $user->createToken('DashKits-login', ['*'], $expires)->plainTextToken,
            'email' => $user->email, 'id' => $user->getKey(), 'expires' => $expires,
        ])->header('Cache-Control', 'no-store');
    })->middleware('throttle:10,1');

    Route::get('me', function (Request $request) {
        return response()->json($request->user()->only('id', 'email'))->header('Cache-Control', 'no-store');
    })->middleware('auth:sanctum');

    Route::post('logout', function (Request $request) {
        $token = $request->user()->currentAccessToken();
        if ($token instanceof \Laravel\Sanctum\PersonalAccessToken) {
            $token->delete();
        }
        return response()->noContent();
    })->middleware('auth:sanctum');
});

if (app()->runningInConsole()) {
    \Illuminate\Support\Facades\Artisan::command('dashkits:password {email}', function () {
        $user = \App\Models\User::where('email', $this->argument('email'))->first();
        if (!$user) {
            $this->error('Compte introuvable. Utiliser une adresse existante.');
            return 1;
        }
        $password = $this->secret('Nouveau mot de passe (12 caractères minimum)');
        if (!$password || mb_strlen($password) < 12 || strlen($password) > 72 ||
            $password !== $this->secret('Confirmer le mot de passe')) {
            $this->error('Confirmation incorrecte ou longueur invalide (72 octets maximum).');
            return 1;
        }
        \Illuminate\Support\Facades\DB::transaction(function () use ($user, $password) {
            $user->forceFill(['password' => \Illuminate\Support\Facades\Hash::make($password)])->save();
            $user->tokens()->where('name', 'DashKits-login')->delete();
        });
        $this->info('Mot de passe enregistré. Les anciennes sessions par mot de passe sont fermées.');
    });
}
