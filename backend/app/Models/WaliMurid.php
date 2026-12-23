<?php

namespace App\Models;

use App\Traits\HasEncryptedSensitiveData;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

class WaliMurid extends Model
{
    use HasEncryptedSensitiveData;

    protected $guarded = ['id'];
    protected $encryptedFields = ['no_kk'];

    protected $hidden = [
        'pin',
    ];

    protected $casts = [
        'is_active'      => 'boolean',
        'is_asatidz'     => 'boolean',
        'is_pin_changed' => 'boolean',
    ];

    protected static function boot()
    {
        parent::boot();

        static::creating(function ($model) {
            if (empty($model->no_registrasi)) {
                $model->no_registrasi = self::generateNoRegistrasi();
            }
        });
    }

    /**
     * Generator nomor registrasi keluarga/wali murid unik & tahan benturan
     */
    public static function generateNoRegistrasi(): string
    {
        $query = DB::table('wali_murids');

        if (DB::getDriverName() === 'sqlite') {
            $query->whereRaw("no_registrasi GLOB '[0-9]*'");
        } else {
            $query->whereRaw("no_registrasi REGEXP '^[0-9]+$'");
        }

        $maxNo = $query->max(DB::raw('CAST(no_registrasi AS UNSIGNED)'));

        $nextNo = $maxNo ? ($maxNo + 1) : 50001;

        while (self::where('no_registrasi', (string) $nextNo)->exists()) {
            $nextNo++;
        }

        return (string) $nextNo;
    }

    // Relasi ke akun User login aplikasi Wali Murid
    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    // Helper cek apakah Wali Murid sudah memiliki akun login
    public function hasAccount(): bool
    {
        return !is_null($this->user_id);
    }

    // Relasi ke tabel Kampung
    public function kampung()
    {
        return $this->belongsTo(Kampung::class, 'kampung_id');
    }

    // Relasi ke tabel Murid
    public function murids()
    {
        return $this->hasMany(Murid::class, 'wali_murid_id');
    }

    // Relasi ke tabel Tagihan Wali Murid (Per KK)
    public function tagihanWaliMurids()
    {
        return $this->hasMany(TagihanWaliMurid::class, 'wali_murid_id');
    }

    /**
     * Scope untuk Wali Murid yang memiliki murid berstatus aktif di tahun pelajaran tertentu
     */
    public function scopeAktifDiTahun($query, $tahunPelajaranId)
    {
        return $query->where('is_active', true)
            ->whereHas('murids', function ($q) use ($tahunPelajaranId) {
                $q->where('status', 'Aktif')
                    ->whereHas('ruangans', function ($rq) use ($tahunPelajaranId) {
                        if ($tahunPelajaranId) {
                            $rq->where('murid_ruangans.tahun_pelajaran_id', $tahunPelajaranId);
                        }
                    });
            });
    }

    /**
     * Generate payload QR Code untuk Login Cepat Aplikasi Wali Murid
     */
    public function getQrLoginPayload(?Murid $murid = null): string
    {
        $appKey = config('app.key') ?? 'mdt_hs_secret_key';
        $authHash = hash_hmac('sha256', $this->no_registrasi . '|' . $this->id, $appKey);

        $payload = [
            'app'           => 'mdt_hidayatus_shibyan',
            'type'          => 'wali_login',
            'no_registrasi' => (string) $this->no_registrasi,
            'wali_id'       => (int) $this->id,
            'nism'          => $murid ? (string) $murid->nism : ($this->murids->first()->nism ?? ''),
            'nama_wali'     => (string) $this->nama_kepala_keluarga,
            'auth_key'      => substr($authHash, 0, 16),
        ];

        return json_encode($payload);
    }
}
