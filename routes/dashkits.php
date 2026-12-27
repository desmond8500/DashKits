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
