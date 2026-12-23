<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Spatie\Permission\Traits\HasRoles;

#[Fillable(['name', 'username', 'email', 'password', 'is_active', 'is_login', 'is_logout', 'tingkat_id', 'last_seen_at'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasFactory, Notifiable, HasRoles, HasApiTokens;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'last_seen_at'      => 'datetime',
            'password'          => 'hashed',
        ];
    }

    public function administrator()
    {
        return $this->hasOne(Administrator::class);
    }
    public function tingkat()
    {
        return $this->belongsTo(Tingkat::class);
    }

    public function ustadz()
    {
        return $this->hasOne(Ustadz::class);
    }

    public function waliMurid()
    {
        return $this->hasOne(WaliMurid::class, 'user_id');
    }

    public function waliMuridAktif(): ?WaliMurid
    {
        return $this->waliMurid()
            ->with(['kampung', 'murids'])
            ->where('is_active', true)
            ->first();
    }

    public function sekretarisRuangans()
    {
        return $this->hasMany(SekretarisRuangan::class, 'user_id');
    }

    public function sekretarisRuanganAktif(?int $tahunPelajaranId = null): ?SekretarisRuangan
    {
        $tahunId = $tahunPelajaranId ?? TahunPelajaran::where('is_active', true)->value('id');

        return $this->sekretarisRuangans()
            ->with(['ruangan.level.tingkat', 'ruangan.waliRuangan', 'murid', 'tahunPelajaran'])
            ->where('is_active', true)
            ->when($tahunId, fn($q) => $q->where('tahun_pelajaran_id', $tahunId))
            ->first();
    }

    public function activityLogs()
    {
        return $this->hasMany(ActivityLog::class);
    }

    public function getFotoUrlAttribute()
    {
        if ($this->administrator && $this->administrator->foto) {
            return asset('storage/' . $this->administrator->foto);
        }
        if ($this->ustadz && $this->ustadz->foto) {
            return $this->ustadz->foto_url ?? asset('storage/' . $this->ustadz->foto);
        }
        $sekretaris = $this->sekretarisRuanganAktif();
        if ($sekretaris && $sekretaris->murid && $sekretaris->murid->foto) {
            return $sekretaris->murid->foto_url;
        }
        return null;
    }

    public function isOnline()
    {
        if (!$this->last_seen_at) {
            return false;
        }
        return \Carbon\Carbon::parse($this->last_seen_at)->diffInMinutes(now()) <= 3;
    }

    // Tampilkan teks kapan terakhir dilihat (Misal: "5 menit yang lalu")
    public function lastSeenText()
    {
        if ($this->isOnline()) {
            return 'Online';
        }
        return $this->last_seen_at ? \Carbon\Carbon::parse($this->last_seen_at)->diffForHumans() : 'Belum pernah login';
    }
}
