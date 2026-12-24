<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('nilai_ujians') && !Schema::hasColumn('nilai_ujians', 'catatan')) {
            Schema::table('nilai_ujians', function (Blueprint $table) {
                $table->text('catatan')->nullable()->after('nilai');
            });
        }

        if (!Schema::hasTable('catatan_kenaikans')) {
            Schema::create('catatan_kenaikans', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('tahun_pelajaran_id');
                $table->unsignedBigInteger('ruangan_id');
                $table->unsignedBigInteger('murid_id');
                $table->text('catatan')->nullable();
                $table->unsignedBigInteger('ustadz_id')->nullable();
                $table->unsignedBigInteger('diinput_oleh')->nullable();
                $table->timestamps();

                $table->unique(['tahun_pelajaran_id', 'murid_id'], 'catatan_kenaikans_tahun_murid_unique');
                $table->index(['tahun_pelajaran_id', 'ruangan_id'], 'catatan_kenaikans_tahun_ruangan_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('catatan_kenaikans');

        if (Schema::hasTable('nilai_ujians') && Schema::hasColumn('nilai_ujians', 'catatan')) {
            Schema::table('nilai_ujians', function (Blueprint $table) {
                $table->dropColumn('catatan');
            });
        }
    }
};
