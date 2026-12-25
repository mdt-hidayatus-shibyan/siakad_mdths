<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('evaluasi_ikhtibars')) {
            DB::statement("ALTER TABLE `evaluasi_ikhtibars` MODIFY `kelompok_pengisi` ENUM('BPH', 'Divisi', 'Ustadz') NOT NULL DEFAULT 'Ustadz'");
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('evaluasi_ikhtibars')) {
            DB::table('evaluasi_ikhtibars')
                ->where('kelompok_pengisi', 'Ustadz')
                ->update(['kelompok_pengisi' => 'BPH']);
            DB::statement("ALTER TABLE `evaluasi_ikhtibars` MODIFY `kelompok_pengisi` ENUM('BPH', 'Divisi') NOT NULL DEFAULT 'BPH'");
        }
    }
};
