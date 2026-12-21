<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('sekretaris_ruangans') && !Schema::hasColumn('sekretaris_ruangans', 'no_hp')) {
            Schema::table('sekretaris_ruangans', function (Blueprint $table) {
                $table->string('no_hp', 25)->nullable()->after('user_id');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('sekretaris_ruangans') && Schema::hasColumn('sekretaris_ruangans', 'no_hp')) {
            Schema::table('sekretaris_ruangans', function (Blueprint $table) {
                $table->dropColumn('no_hp');
            });
        }
    }
};
