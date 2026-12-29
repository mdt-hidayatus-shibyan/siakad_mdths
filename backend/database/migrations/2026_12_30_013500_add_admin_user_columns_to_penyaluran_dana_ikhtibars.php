<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('penyaluran_dana_ikhtibars')) {
            Schema::table('penyaluran_dana_ikhtibars', function (Blueprint $table) {
                if (!Schema::hasColumn('penyaluran_dana_ikhtibars', 'disalurkan_oleh_user_id')) {
                    $table->foreignId('disalurkan_oleh_user_id')
                        ->nullable()
                        ->after('disalurkan_oleh_id')
                        ->constrained('users')
                        ->nullOnDelete();
                }
                if (!Schema::hasColumn('penyaluran_dana_ikhtibars', 'penerima_user_id')) {
                    $table->foreignId('penerima_user_id')
                        ->nullable()
                        ->after('penerima_panitia_id')
                        ->constrained('users')
                        ->nullOnDelete();
                }
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('penyaluran_dana_ikhtibars')) {
            Schema::table('penyaluran_dana_ikhtibars', function (Blueprint $table) {
                if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'disalurkan_oleh_user_id')) {
                    $table->dropConstrainedForeignId('disalurkan_oleh_user_id');
                }
                if (Schema::hasColumn('penyaluran_dana_ikhtibars', 'penerima_user_id')) {
                    $table->dropConstrainedForeignId('penerima_user_id');
                }
            });
        }
    }
};
