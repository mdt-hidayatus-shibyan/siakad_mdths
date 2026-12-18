<?php

namespace App\Models\Ujian;

use App\Models\Semester;
use App\Models\TahunPelajaran;
use App\Models\Tingkat;
use Illuminate\Database\Eloquent\Model;

class Ujian extends Model
{
    protected $fillable = [
        'tahun_pelajaran_id',
        'nama_ujian',
        'semester_id',
        'tingkat_id',
        'tipe_ujian',
        'tanggal_mulai',
        'tanggal_selesai',
        'is_active',
    ];

    protected $casts = [
        'tanggal_mulai' => 'date',
        'tanggal_selesai' => 'date',
        'is_active' => 'boolean',
    ];

    public function tingkat()
    {
        return $this->belongsTo(Tingkat::class, 'tingkat_id');
    }

    public function tahunPelajaran()
    {
        return $this->belongsTo(TahunPelajaran::class, 'tahun_pelajaran_id');
    }

    public function semester_relasi()
    {
        return $this->belongsTo(Semester::class, 'semester_id');
    }

    public function semester()
    {
        return $this->belongsTo(Semester::class, 'semester_id');
    }

    public function jadwalUjians()
    {
        return $this->hasMany(JadwalUjian::class, 'ujian_id');
    }

    public function presensiUjians()
    {
        return $this->hasMany(PresensiUjian::class, 'ujian_id');
    }

    public function dispensasiUjians()
    {
        return $this->hasMany(DispensasiUjian::class, 'ujian_id');
    }

    public static function isKelasAkhir(string|null $levelNama): bool
    {
        return in_array($levelNama, ['3 TPQ', '6 IBT', '3 TSA']);
    }

    public function scopeBerlakuUntukLevel($query, $level)
    {
        if (is_numeric($level)) {
            $level = \App\Models\Level::find($level);
        }
        if (!$level) {
            return $query;
        }

        $levelNama = $level->nama_level ?? '';
        $isKelasAkhir = self::isKelasAkhir($levelNama);

        $query->where('tipe_ujian', '!=', 'IMNI');

        if ($isKelasAkhir) {
            $query->where('tipe_ujian', 'IMDA 1');
        } else {
            $query->whereIn('tipe_ujian', ['IMDA 1', 'IMDA 2', 'IMDA 3']);
        }

        if ($level->tingkat_id) {
            $query->where(function ($q) use ($level) {
                $q->whereNull('tingkat_id')
                  ->orWhere('tingkat_id', $level->tingkat_id);
            });
        }

        return $query;
    }

    public function isBerlakuUntukLevel($level): bool
    {
        if (is_numeric($level)) {
            $level = \App\Models\Level::find($level);
        }
        if (!$level) {
            return true;
        }

        if ($this->tipe_ujian === 'IMNI') {
            return false;
        }

        $levelNama = $level->nama_level ?? '';
        $isKelasAkhir = self::isKelasAkhir($levelNama);

        if ($isKelasAkhir && in_array($this->tipe_ujian, ['IMDA 2', 'IMDA 3'])) {
            return false;
        }

        if ($this->tingkat_id !== null && $level->tingkat_id !== null && (int)$this->tingkat_id !== (int)$level->tingkat_id) {
            return false;
        }

        return true;
    }

    public function isImni(): bool
    {
        return strtoupper((string) $this->tipe_ujian) === 'IMNI';
    }

    public function appliesToLevelInPresensi($level): bool
    {
        if (is_numeric($level)) {
            $level = \App\Models\Level::find($level);
        }
        if (!$level) {
            return !$this->isImni();
        }

        if ($this->isImni()) {
            if (!self::isKelasAkhir($level->nama_level ?? null)) {
                return false;
            }
            if ($this->tingkat_id !== null && $level->tingkat_id !== null && (int) $this->tingkat_id !== (int) $level->tingkat_id) {
                return false;
            }
            return true;
        }

        return $this->isBerlakuUntukLevel($level);
    }

    public static function resolveForTanggalAndLevel(
        string $tanggal,
        $level = null,
        $ujiansOnDate = null,
        $jadwalUjiansOnDate = null
    ): ?self {
        if (is_numeric($level)) {
            $level = \App\Models\Level::find($level);
        }
        if (!$level) {
            return self::findGlobalNonImniForTanggal($tanggal, $ujiansOnDate, $jadwalUjiansOnDate);
        }

        $tglStr = \Carbon\Carbon::parse($tanggal)->format('Y-m-d');

        $ujians = $ujiansOnDate !== null
            ? $ujiansOnDate->filter(function ($u) use ($tglStr) {
                $mulai = $u->tanggal_mulai ? \Carbon\Carbon::parse($u->tanggal_mulai)->format('Y-m-d') : null;
                $selesai = $u->tanggal_selesai ? \Carbon\Carbon::parse($u->tanggal_selesai)->format('Y-m-d') : null;
                return $mulai && $selesai && $tglStr >= $mulai && $tglStr <= $selesai;
            })
            : self::whereDate('tanggal_mulai', '<=', $tglStr)
                ->whereDate('tanggal_selesai', '>=', $tglStr)
                ->get();

        $jadwalUjians = $jadwalUjiansOnDate !== null
            ? $jadwalUjiansOnDate->filter(function ($ju) use ($tglStr, $level) {
                $tglJu = $ju->tanggal_ujian ? \Carbon\Carbon::parse($ju->tanggal_ujian)->format('Y-m-d') : null;
                return $tglJu === $tglStr && (int) $ju->level_id === (int) $level->id;
            })
            : JadwalUjian::with('ujian')
                ->whereDate('tanggal_ujian', $tglStr)
                ->where('level_id', $level->id)
                ->get();

        // 1. Prioritaskan deteksi Masa Ujian IMNI jika level merupakan kelas IMNI (3 TPQ / 6 IBT / 3 TSA)
        if (self::isKelasAkhir($level->nama_level ?? null)) {
            $imniUjian = $ujians->first(fn($u) => $u->isImni() && $u->appliesToLevelInPresensi($level));
            if ($imniUjian) {
                return $imniUjian;
            }

            $jadwalImni = $jadwalUjians->first(fn($ju) => $ju->ujian && $ju->ujian->isImni() && $ju->ujian->appliesToLevelInPresensi($level));
            if ($jadwalImni) {
                return $jadwalImni->ujian;
            }
        }

        // 2. Cek Ujian Madrasah reguler (IMDA 1/2/3) sesuai level
        $regulerUjian = $ujians->first(fn($u) => !$u->isImni() && $u->appliesToLevelInPresensi($level));
        if ($regulerUjian) {
            return $regulerUjian;
        }

        $jadwalReguler = $jadwalUjians->first(fn($ju) => $ju->ujian && !$ju->ujian->isImni() && $ju->ujian->appliesToLevelInPresensi($level));
        return $jadwalReguler?->ujian;
    }

    public static function findGlobalNonImniForTanggal(
        string $tanggal,
        $ujiansOnDate = null,
        $jadwalUjiansOnDate = null
    ): ?self {
        $tglStr = \Carbon\Carbon::parse($tanggal)->format('Y-m-d');

        $ujians = $ujiansOnDate !== null
            ? $ujiansOnDate->filter(function ($u) use ($tglStr) {
                $mulai = $u->tanggal_mulai ? \Carbon\Carbon::parse($u->tanggal_mulai)->format('Y-m-d') : null;
                $selesai = $u->tanggal_selesai ? \Carbon\Carbon::parse($u->tanggal_selesai)->format('Y-m-d') : null;
                return $mulai && $selesai && $tglStr >= $mulai && $tglStr <= $selesai;
            })
            : self::whereDate('tanggal_mulai', '<=', $tglStr)
                ->whereDate('tanggal_selesai', '>=', $tglStr)
                ->get();

        $nonImni = $ujians->first(fn($u) => !$u->isImni());
        if ($nonImni) {
            return $nonImni;
        }

        $jadwalUjians = $jadwalUjiansOnDate !== null
            ? $jadwalUjiansOnDate->filter(function ($ju) use ($tglStr) {
                $tglJu = $ju->tanggal_ujian ? \Carbon\Carbon::parse($ju->tanggal_ujian)->format('Y-m-d') : null;
                return $tglJu === $tglStr;
            })
            : JadwalUjian::with('ujian')
                ->whereDate('tanggal_ujian', $tglStr)
                ->get();

        return $jadwalUjians->first(fn($ju) => $ju->ujian && !$ju->ujian->isImni())?->ujian;
    }

    public static function hasActiveImniForTanggal(string $tanggal): bool
    {
        $tglStr = \Carbon\Carbon::parse($tanggal)->format('Y-m-d');

        $hasImni = self::where('tipe_ujian', 'IMNI')
            ->whereDate('tanggal_mulai', '<=', $tglStr)
            ->whereDate('tanggal_selesai', '>=', $tglStr)
            ->exists();

        if ($hasImni) {
            return true;
        }

        return JadwalUjian::whereDate('tanggal_ujian', $tglStr)
            ->whereHas('ujian', fn($q) => $q->where('tipe_ujian', 'IMNI'))
            ->exists();
    }

    public function pengecualianUjians()
    {
        return $this->hasMany(PengecualianUjian::class, 'ujian_id');
    }

    /**
     * Mengambil item ujian default dari koleksi (prioritas is_active = true).
     */
    public static function defaultSelected($ujians, bool $fallbackFirst = false)
    {
        $active = $ujians->firstWhere('is_active', true);
        if ($active) {
            return $active;
        }

        return $fallbackFirst ? $ujians->first() : null;
    }

    /**
     * Mengambil ID ujian default dari koleksi (prioritas is_active = true).
     */
    public static function defaultSelectedId($ujians, bool $fallbackFirst = false): ?int
    {
        $item = self::defaultSelected($ujians, $fallbackFirst);
        if (!$item) {
            return null;
        }

        $id = is_array($item) ? ($item['id'] ?? null) : ($item->id ?? null);

        return $id ? (int) $id : null;
    }
}
