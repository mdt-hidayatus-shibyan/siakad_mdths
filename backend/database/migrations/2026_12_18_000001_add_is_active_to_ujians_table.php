<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (Schema::hasTable('ujians') && !Schema::hasColumn('ujians', 'is_active')) {
            Schema::table('ujians', function (Blueprint $table) {
                $table->boolean('is_active')->default(false)->after('tanggal_selesai');
            });
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasTable('ujians') && Schema::hasColumn('ujians', 'is_active')) {
            Schema::table('ujians', function (Blueprint $table) {
                $table->dropColumn('is_active');
            });
        }
    }
};
