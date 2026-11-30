<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Phase 18: company staff role "admin" and member logins (a family login that sees one member only).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->enum('role', ['super_admin', 'admin', 'family_owner', 'family_user'])
                ->default('family_user')
                ->change();
        });

        Schema::table('users', function (Blueprint $table) {
            // A member login sees and manages only this member. Null = the whole family (owner, family login).
            // No foreign key on purpose: when the member is deleted the id stays, so the (switched off)
            // login can never turn into a whole-family login by someone switching it on again.
            $table->unsignedBigInteger('member_id')
                ->nullable()
                ->after('family_id')
                ->index();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['member_id']);
            $table->dropColumn('member_id');
        });

        Schema::table('users', function (Blueprint $table) {
            $table->enum('role', ['super_admin', 'family_owner', 'family_user'])
                ->default('family_user')
                ->change();
        });
    }
};
