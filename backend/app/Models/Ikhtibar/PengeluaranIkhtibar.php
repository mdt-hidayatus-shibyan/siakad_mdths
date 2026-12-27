<?php

namespace App\Models\Ikhtibar;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PengeluaranIkhtibar extends Model
{
    use HasFactory;

    protected $table = 'pengeluaran_ikhtibars';

    protected $fillable = [
        'kegiatan_ikhtibar_id',
        'divisi_ikhtibar_id',
        'kode_spj',
        'judul_pengeluaran',
        'rincian_item',
        'nominal',
        'tanggal_nota',
        'nama_toko_penerima',
        'metode_pembayaran',
        'bukti_nota',
        'diinput_oleh_id',
        'status_verifikasi',
        'diverifikasi_oleh_id',
        'catatan_verifikasi',
    ];

    protected $casts = [
        'nominal'      => 'decimal:2',
        'tanggal_nota' => 'date',
    ];

    public function kegiatanIkhtibar()
    {
        return $this->belongsTo(KegiatanIkhtibar::class, 'kegiatan_ikhtibar_id');
    }

    public function divisi()
    {
        return $this->belongsTo(DivisiIkhtibar::class, 'divisi_ikhtibar_id');
    }

    public function diinputOleh()
    {
        return $this->belongsTo(PanitiaIkhtibar::class, 'diinput_oleh_id');
    }

    public function diverifikasiOleh()
    {
        return $this->belongsTo(PanitiaIkhtibar::class, 'diverifikasi_oleh_id');
    }

    /**
     * Accessor: URL Foto / Berkas Bukti Nota SPJ
     */
    public function getBuktiNotaUrlAttribute(): ?string
    {
        if (!$this->bukti_nota) {
            return null;
        }

        if (str_starts_with($this->bukti_nota, 'http://') || str_starts_with($this->bukti_nota, 'https://')) {
            return $this->bukti_nota;
        }

        return asset('storage/' . ltrim($this->bukti_nota, '/'));
    }

    /**
     * Generator Kode Transaksi SPJ (aman terhadap penghapusan data / celah nomor urut)
     */
    public static function generateKodeSpj($kodeDivisi = 'BPH', $tahun = null): string
    {
        $tahun = $tahun ?? date('Y');
        $cleanDiv = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', (string) $kodeDivisi)) ?: 'BPH';
        $prefix = sprintf('SPJ-IKH/%s/%s/', $tahun, $cleanDiv);

        $lastNumber = 0;
        $existingCodes = static::where('kode_spj', 'like', "SPJ-IKH/{$tahun}/%")->pluck('kode_spj');
        foreach ($existingCodes as $code) {
            if (preg_match('/\/(\d+)$/', (string) $code, $matches)) {
                $num = (int) $matches[1];
                if ($num > $lastNumber) {
                    $lastNumber = $num;
                }
            }
        }

        $next = max($lastNumber + 1, static::whereYear('tanggal_nota', $tahun)->count() + 1);
        $kode = sprintf('%s%04d', $prefix, $next);

        while (static::where('kode_spj', $kode)->exists()) {
            $next++;
            $kode = sprintf('%s%04d', $prefix, $next);
        }

        return $kode;
    }
}

