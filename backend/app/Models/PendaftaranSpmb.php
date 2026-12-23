<?php

namespace App\Models;

use App\Traits\HasEncryptedSensitiveData;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class PendaftaranSpmb extends Model
{
    use HasFactory, HasEncryptedSensitiveData;

    protected $table = 'pendaftaran_spmbs';

    protected $guarded = ['id'];

    protected $encryptedFields = ['nik', 'nik_ayah', 'nik_ibu'];

    protected $casts = [
        'tanggal_lahir' => 'date',
        'tanggal_verifikasi' => 'datetime',
    ];

    public function tahunPelajaran()
    {
        return $this->belongsTo(TahunPelajaran::class, 'tahun_pelajaran_id');
    }

    public function level()
    {
        return $this->belongsTo(Level::class, 'level_id');
    }

    public function waliMurid()
    {
        return $this->belongsTo(WaliMurid::class, 'wali_murid_id');
    }

    public function murid()
    {
        return $this->belongsTo(Murid::class, 'murid_id');
    }

    public function verifier()
    {
        return $this->belongsTo(User::class, 'verified_by');
    }

    /**
     * Accessor Foto URL
     */
    public function getFotoUrlAttribute()
    {
        if (!$this->foto) {
            return null;
        }

        if (str_starts_with($this->foto, 'http://') || str_starts_with($this->foto, 'https://')) {
            return $this->foto;
        }

        if (str_starts_with($this->foto, 'storage/')) {
            return asset($this->foto);
        }

        return asset('storage/' . $this->foto);
    }

    /**
     * Helper generator nomor pendaftaran otomatis yang tahan benturan
     */
    public static function generateNomorPendaftaran($tahunId = null)
    {
        $tahun = TahunPelajaran::find($tahunId) ?? TahunPelajaran::where('is_active', true)->first();
        $tahunStr = date('Y');

        if ($tahun && $tahun->nama_masehi) {
            $parts = explode('-', $tahun->nama_masehi);
            $tahunStr = trim($parts[0]);
        }

        $prefix = 'SPMB-' . $tahunStr . '-';

        $latest = self::where('nomor_pendaftaran', 'LIKE', $prefix . '%')
            ->orderByRaw('CAST(SUBSTRING(nomor_pendaftaran, ' . (strlen($prefix) + 1) . ') AS UNSIGNED) DESC')
            ->first();

        $lastNumber = 0;
        if ($latest) {
            $lastNumber = (int) substr($latest->nomor_pendaftaran, strlen($prefix));
        }

        $nextNumber = $lastNumber + 1;
        $nomorPendaftaran = $prefix . str_pad($nextNumber, 4, '0', STR_PAD_LEFT);

        while (self::where('nomor_pendaftaran', $nomorPendaftaran)->exists()) {
            $nextNumber++;
            $nomorPendaftaran = $prefix . str_pad($nextNumber, 4, '0', STR_PAD_LEFT);
        }

        return $nomorPendaftaran;
    }

    /**
     * Sinkronisasi otomatis status_pembayaran pada pendaftaran_spmbs
     * ketika TagihanMurid berkode SPMB% dilunasi atau dibatalkan dari kasir.
     */
    public static function syncStatusPembayaranForMurid(int $muridId, ?int $tahunPelajaranId = null): void
    {
        $pendaftarans = self::where('murid_id', $muridId)
            ->when($tahunPelajaranId, fn($q) => $q->where('tahun_pelajaran_id', $tahunPelajaranId))
            ->get();

        foreach ($pendaftarans as $pendaftaran) {
            if ($pendaftaran->status_pembayaran === 'Gratis') {
                continue;
            }

            $spmbTagihans = TagihanMurid::where('murid_id', $muridId)
                ->whereHas('pengaturanTagihan', function ($q) use ($pendaftaran) {
                    $q->where('tahun_pelajaran_id', $pendaftaran->tahun_pelajaran_id)
                        ->whereRaw("UPPER(kode_tagihan) LIKE 'SPMB%'");
                })
                ->get();

            if ($spmbTagihans->isEmpty()) {
                continue;
            }

            $semuaLunas = $spmbTagihans->every(fn($t) => in_array($t->status_bayar, ['Lunas', 'Ditanggung Donatur'], true));
            $statusBaru = $semuaLunas ? 'Lunas' : 'Belum Lunas';
            $nominalTotal = (int) $spmbTagihans->sum('nominal_tagihan');

            $updateData = [];
            if ($pendaftaran->status_pembayaran !== $statusBaru) {
                $updateData['status_pembayaran'] = $statusBaru;
            }
            if ((int) ($pendaftaran->nominal_biaya ?? 0) <= 0 && $nominalTotal > 0) {
                $updateData['nominal_biaya'] = $nominalTotal;
            }

            if (!empty($updateData)) {
                $pendaftaran->update($updateData);
            }
        }
    }
}
