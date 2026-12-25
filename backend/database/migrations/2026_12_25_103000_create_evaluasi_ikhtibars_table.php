<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('evaluasi_ikhtibars')) {
            Schema::create('evaluasi_ikhtibars', function (Blueprint $table) {
                $table->id();
                $table->unsignedBigInteger('kegiatan_ikhtibar_id');
                $table->unsignedBigInteger('tahun_pelajaran_id');
                $table->enum('tahap', ['pra_acara', 'saat_acara', 'pasca_acara'])->default('pra_acara');
                $table->enum('kelompok_pengisi', ['BPH', 'Divisi'])->default('BPH');
                $table->string('jabatan_pengisi', 120)->nullable();
                $table->unsignedBigInteger('divisi_ikhtibar_id')->nullable();
                $table->unsignedBigInteger('panitia_ikhtibar_id')->nullable();
                $table->unsignedBigInteger('ustadz_id')->nullable();
                $table->unsignedBigInteger('diinput_oleh');
                $table->string('judul', 200);
                $table->text('catatan_evaluasi');
                $table->text('saran_perbaikan')->nullable();
                $table->date('tanggal_evaluasi')->nullable();
                $table->timestamps();

                $table->index(['tahun_pelajaran_id', 'tahap'], 'evaluasi_ikhtibars_tahun_tahap_idx');
                $table->index(['kegiatan_ikhtibar_id', 'divisi_ikhtibar_id'], 'evaluasi_ikhtibars_kegiatan_divisi_idx');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('evaluasi_ikhtibars');
    }
};
