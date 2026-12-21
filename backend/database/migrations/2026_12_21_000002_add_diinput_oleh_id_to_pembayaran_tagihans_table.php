<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('pembayaran_tagihans') && !Schema::hasColumn('pembayaran_tagihans', 'diinput_oleh_id')) {
            Schema::table('pembayaran_tagihans', function (Blueprint $table) {
                $table->foreignId('diinput_oleh_id')
                    ->nullable()
                    ->after('catatan')
                    ->constrained('users')
                    ->nullOnDelete();
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('pembayaran_tagihans') && Schema::hasColumn('pembayaran_tagihans', 'diinput_oleh_id')) {
            Schema::table('pembayaran_tagihans', function (Blueprint $table) {
                $table->dropConstrainedForeignId('diinput_oleh_id');
            });
        }
    }
};
