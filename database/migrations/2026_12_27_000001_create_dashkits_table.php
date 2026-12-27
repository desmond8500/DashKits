<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('dashkits', function (Blueprint $table) {
            $table->string('owner', 191)->primary();
            $table->unsignedBigInteger('version');
            $table->longText('payload');
        });
    }
    public function down(): void { Schema::dropIfExists('dashkits'); }
};
