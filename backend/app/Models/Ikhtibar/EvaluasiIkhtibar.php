<?php

namespace App\Models\Ikhtibar;

use App\Models\TahunPelajaran;
use App\Models\User;
use App\Models\Ustadz;
use Illuminate\Database\Eloquent\Model;

class EvaluasiIkhtibar extends Model
{
    protected $table = 'evaluasi_ikhtibars';

    public const TAHAP_LABELS = [
        'pra_acara'   => 'Pra Acara',
        'saat_acara'  => 'Saat Acara',
        'pasca_acara' => 'Pasca Acara',
    ];

    protected $fillable = [
        'kegiatan_ikhtibar_id',
        'tahun_pelajaran_id',
        'tahap',
        'kelompok_pengisi',
        'jabatan_pengisi',
        'divisi_ikhtibar_id',
        'panitia_ikhtibar_id',
        'ustadz_id',
        'diinput_oleh',
        'judul',
        'catatan_evaluasi',
        'saran_perbaikan',
        'tanggal_evaluasi',
    ];

    protected $casts = [
        'tanggal_evaluasi' => 'date',
    ];

    public function kegiatanIkhtibar()
    {
        return $this->belongsTo(KegiatanIkhtibar::class, 'kegiatan_ikhtibar_id');
    }

    public function tahunPelajaran()
    {
        return $this->belongsTo(TahunPelajaran::class, 'tahun_pelajaran_id');
    }

    public function divisi()
    {
        return $this->belongsTo(DivisiIkhtibar::class, 'divisi_ikhtibar_id');
    }

    public function panitia()
    {
        return $this->belongsTo(PanitiaIkhtibar::class, 'panitia_ikhtibar_id');
    }

    public function ustadz()
    {
        return $this->belongsTo(Ustadz::class, 'ustadz_id');
    }

    public function penginput()
    {
        return $this->belongsTo(User::class, 'diinput_oleh');
    }

    public function getTahapLabelAttribute(): string
    {
        return self::TAHAP_LABELS[$this->tahap] ?? $this->tahap;
    }

    public function getNamaPenginputAttribute(): string
    {
        return $this->ustadz?->nama_lengkap
            ?? $this->penginput?->ustadz?->nama_lengkap
            ?? $this->penginput?->name
            ?? 'Panitia';
    }
}
