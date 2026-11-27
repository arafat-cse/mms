<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class () extends Migration {
    /**
     * Phones that receive push alerts (Firebase Cloud Messaging tokens), one row per app install.
     * A row belongs to the app login (Sanctum token) that registered it: when that login ends
     * (log out, password change, switched off) the row is deleted with it.
     */
    public function up(): void
    {
        Schema::create('push_tokens', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('personal_access_token_id')->constrained('personal_access_tokens')->cascadeOnDelete();
            $table->text('token');
            $table->char('token_hash', 64)->unique();
            $table->string('platform', 20)->default('android');
            $table->string('locale', 5)->default('en');
            $table->timestamp('last_used_at')->nullable();
            $table->timestamps();

            $table->index('user_id');
        });

        // Which alerts were already pushed (a missed dose once; a temperature or offline episode once).
        Schema::create('push_alerts_sent', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 20);
            $table->string('subject', 60);
            $table->timestamp('sent_at');

            $table->unique(['kind', 'subject']);
            $table->index('sent_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('push_alerts_sent');
        Schema::dropIfExists('push_tokens');
    }
};
