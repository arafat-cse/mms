<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class () extends Migration {
    /**
     * Phone control of doses.
     *
     * resolved_via / resolved_at: who closed the dose (box button, the app or website, or the server
     * sweep). The box is told about doses closed from the phone so it stops its buzzer and light.
     * due_pushed_at / resolved_pushed_at: the "time for your medicine" push and the "it is done,
     * clear it" push are each sent once per dose.
     */
    public function up(): void
    {
        Schema::table('dose_logs', function (Blueprint $table) {
            $table->string('resolved_via', 10)->nullable()->after('confirmed_at');
            $table->timestamp('resolved_at')->nullable()->after('resolved_via');
            $table->timestamp('due_pushed_at')->nullable()->after('resolved_at');
            $table->timestamp('resolved_pushed_at')->nullable()->after('due_pushed_at');

            $table->index(['member_id', 'resolved_via', 'resolved_at']);
        });
    }

    public function down(): void
    {
        Schema::table('dose_logs', function (Blueprint $table) {
            $table->dropIndex(['member_id', 'resolved_via', 'resolved_at']);
            $table->dropColumn(['resolved_via', 'resolved_at', 'due_pushed_at', 'resolved_pushed_at']);
        });
    }
};
