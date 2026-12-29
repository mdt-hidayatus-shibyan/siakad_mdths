<?php

namespace App\Models\Ujian;

use App\Models\Level;
use App\Models\MataPelajaran;
use App\Models\Ustadz;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Model;

class JadwalUjian extends Model
{
    protected $table = 'jadwal_ujians';

    protected $fillable = [
        'ujian_id',
        'mata_pelajaran_id',
        'nama_mata_pelajaran_custom',
        'tanggal_ujian',
        'waktu_mulai',
        'waktu_selesai',
        'level_id',
        'ustadz_id',
    ];

    protected $casts = [
        'tanggal_ujian' => 'date',
    ];

    // Relasi
    public function ujian()
    {
        return $this->belongsTo(Ujian::class);
    }

    public function mataPelajaran()
    {
        return $this->belongsTo(MataPelajaran::class);
    }

    public function getNamaMapelAttribute()
    {
        if ($this->mata_pelajaran_id && $this->mataPelajaran) {
            return $this->mataPelajaran->nama_mapel;
        }
        return $this->nama_mata_pelajaran_custom ?? '-';
    }

    public function getHariTanggalAttribute()
    {
        $raw = $this->getRawOriginal('tanggal_ujian');
        if (!$raw) return '-';
        return \Carbon\Carbon::parse($raw)->locale('id')->isoFormat('dddd, D MMMM YYYY');
    }

    public function getHariTanggalSingkatAttribute()
    {
        $raw = $this->getRawOriginal('tanggal_ujian');
        if (!$raw) return '-';
        return \Carbon\Carbon::parse($raw)->locale('id')->isoFormat('dddd, DD MMM YYYY');
    }

    public function getJamMulaiFormatAttribute()
    {
        $raw = $this->getRawOriginal('waktu_mulai');
        return $raw ? substr($raw, 0, 5) : '07:30';
    }

    public function getJamSelesaiFormatAttribute()
    {
        $raw = $this->getRawOriginal('waktu_selesai');
        return $raw ? substr($raw, 0, 5) : '09:00';
    }

    public function level()
    {
        return $this->belongsTo(Level::class);
    }

    public function pengawas()
    {
        return $this->belongsTo(Ustadz::class, 'ustadz_id');
    }

    public function nilaiUjians()
    {
        return $this->hasMany(NilaiUjian::class, 'jadwal_ujian_id');
    }

    public function presensiUjians()
    {
        return $this->hasMany(PresensiUjian::class, 'jadwal_ujian_id');
    }

    public function presensiPengawas()
    {
        return $this->hasMany(PresensiPengawasUjian::class, 'jadwal_ujian_id');
    }

    /**
     * Sinkronisasi massal jadwal ujian untuk satu level tanpa menghapus ID jadwal
     * yang masih dipakai atau sudah memiliki nilai/presensi (mencegah cascade delete).
     *
     * @param  int    $targetUjianId  ID ujian tujuan untuk jadwal baru / update
     * @param  array  $scopeUjianIds  Seluruh ID ujian dalam cakupan (misal semua IMNI tahun berjalan)
     * @param  int    $levelId        ID level / kelas
     * @param  array  $jadwalInput    Payload array [tanggal => [sesi => [...]]]
     * @return array{updated: int, created: int, deleted: int, protected: array<int, string>}
     */
    public static function syncForLevel(int $targetUjianId, array $scopeUjianIds, int $levelId, array $jadwalInput): array
    {
        $scopeIds = array_values(array_unique(array_filter(array_map('intval', $scopeUjianIds))));
        if (!in_array($targetUjianId, $scopeIds, true)) {
            $scopeIds[] = $targetUjianId;
        }

        // Ambil semua jadwal eksisting pada cakupan ini beserta jumlah data terkait
        $existingJadwals = static::with(['mataPelajaran'])
            ->withCount(['nilaiUjians', 'presensiUjians', 'presensiPengawas'])
            ->whereIn('ujian_id', $scopeIds)
            ->where('level_id', $levelId)
            ->orderBy('id', 'asc')
            ->get()
            ->keyBy('id');

        $makeMapelKey = static function ($mapelId, $customName): ?string {
            if (!empty($mapelId)) {
                return 'mapel:' . (int) $mapelId;
            }
            $clean = mb_strtolower(trim((string) $customName));
            return $clean !== '' ? 'custom:' . $clean : null;
        };

        // Kumpulkan baris valid yang disubmit dari form
        $submittedRows = [];
        foreach ($jadwalInput as $tanggal => $sesions) {
            if (!is_array($sesions)) {
                continue;
            }
            foreach ($sesions as $sesi => $data) {
                if (!is_array($data)) {
                    continue;
                }
                $waktuMulai = trim((string) ($data['waktu_mulai'] ?? ''));
                $mapelId = !empty($data['mata_pelajaran_id']) ? (int) $data['mata_pelajaran_id'] : null;
                $customName = isset($data['nama_mata_pelajaran_custom']) && trim((string) $data['nama_mata_pelajaran_custom']) !== ''
                    ? trim((string) $data['nama_mata_pelajaran_custom'])
                    : null;

                if ($waktuMulai !== '' && ($mapelId !== null || $customName !== null)) {
                    $submittedRows[] = [
                        'id'                         => !empty($data['id']) ? (int) $data['id'] : null,
                        'tanggal_ujian'              => $tanggal,
                        'waktu_mulai'                => $waktuMulai,
                        'waktu_selesai'              => !empty($data['waktu_selesai']) ? $data['waktu_selesai'] : null,
                        'mata_pelajaran_id'          => $mapelId,
                        'nama_mata_pelajaran_custom' => $customName,
                        'ustadz_id'                  => !empty($data['ustadz_id']) ? (int) $data['ustadz_id'] : null,
                        'mapel_key'                  => $makeMapelKey($mapelId, $customName),
                    ];
                }
            }
        }

        $claimedExistingIds = [];
        $matchedRowToExisting = [];

        // PASS 1a: Cocokkan exact ID + MAPEL yang sama
        foreach ($submittedRows as $idx => $row) {
            if ($row['id'] && $existingJadwals->has($row['id']) && !isset($claimedExistingIds[$row['id']])) {
                $existing = $existingJadwals->get($row['id']);
                $existingKey = $makeMapelKey($existing->mata_pelajaran_id, $existing->nama_mata_pelajaran_custom);
                if ($row['mapel_key'] !== null && $existingKey === $row['mapel_key']) {
                    $claimedExistingIds[$existing->id] = true;
                    $matchedRowToExisting[$idx] = $existing->id;
                }
            }
        }

        // PASS 1b: Cocokkan MAPEL yang sama meski dipindah hari/sesi (aman saat tukar hari / geser jadwal)
        foreach ($submittedRows as $idx => $row) {
            if (isset($matchedRowToExisting[$idx]) || $row['mapel_key'] === null) {
                continue;
            }
            $candidate = $existingJadwals
                ->filter(function ($ex) use ($claimedExistingIds, $makeMapelKey, $row) {
                    if (isset($claimedExistingIds[$ex->id])) {
                        return false;
                    }
                    return $makeMapelKey($ex->mata_pelajaran_id, $ex->nama_mata_pelajaran_custom) === $row['mapel_key'];
                })
                ->sortByDesc(fn($ex) => ($ex->nilai_ujians_count * 1000) + $ex->presensi_ujians_count + $ex->presensi_pengawas_count)
                ->first();

            if ($candidate) {
                $claimedExistingIds[$candidate->id] = true;
                $matchedRowToExisting[$idx] = $candidate->id;
            }
        }

        // PASS 2: Cocokkan ID baris eksisting yang belum memiliki nilai/presensi (saat ganti mapel di slot kosong)
        foreach ($submittedRows as $idx => $row) {
            if (isset($matchedRowToExisting[$idx]) || !$row['id']) {
                continue;
            }
            if ($existingJadwals->has($row['id']) && !isset($claimedExistingIds[$row['id']])) {
                $existing = $existingJadwals->get($row['id']);
                $hasData = ($existing->nilai_ujians_count > 0 || $existing->presensi_ujians_count > 0 || $existing->presensi_pengawas_count > 0);
                if (!$hasData) {
                    $claimedExistingIds[$existing->id] = true;
                    $matchedRowToExisting[$idx] = $existing->id;
                }
            }
        }

        $updated = 0;
        $created = 0;

        // Eksekusi UPDATE di tempat untuk jadwal yang cocok, dan CREATE untuk jadwal baru
        foreach ($submittedRows as $idx => $row) {
            $payload = [
                'ujian_id'                   => $targetUjianId,
                'level_id'                   => $levelId,
                'tanggal_ujian'              => $row['tanggal_ujian'],
                'waktu_mulai'                => $row['waktu_mulai'],
                'waktu_selesai'              => $row['waktu_selesai'],
                'mata_pelajaran_id'          => $row['mata_pelajaran_id'],
                'nama_mata_pelajaran_custom' => $row['nama_mata_pelajaran_custom'],
                'ustadz_id'                  => $row['ustadz_id'],
            ];

            if (isset($matchedRowToExisting[$idx])) {
                $existing = $existingJadwals->get($matchedRowToExisting[$idx]);
                $oldUjianId = (int) $existing->ujian_id;
                $existing->update($payload);

                // Jika ujian_id berubah (misal konsolidasi IMNI per tingkat), ikut sinkronkan ujian_id di nilai & presensi
                if ($oldUjianId !== $targetUjianId) {
                    NilaiUjian::where('jadwal_ujian_id', $existing->id)->update(['ujian_id' => $targetUjianId]);
                    PresensiUjian::where('jadwal_ujian_id', $existing->id)->update(['ujian_id' => $targetUjianId]);
                }

                $updated++;
            } else {
                static::create($payload);
                $created++;
            }
        }

        // PASS 3: Hapus jadwal yang tidak lagi ada di form HANYA jika belum punya nilai/presensi
        $deleted = 0;
        $protected = [];

        foreach ($existingJadwals as $existing) {
            if (isset($claimedExistingIds[$existing->id])) {
                continue;
            }

            $hasData = ($existing->nilai_ujians_count > 0 || $existing->presensi_ujians_count > 0 || $existing->presensi_pengawas_count > 0);
            if ($hasData) {
                $protected[] = $existing->nama_mapel . ' (' . Carbon::parse($existing->tanggal_ujian)->format('d/m/Y') . ')';
            } else {
                $existing->delete();
                $deleted++;
            }
        }

        return [
            'updated'   => $updated,
            'created'   => $created,
            'deleted'   => $deleted,
            'protected' => $protected,
        ];
    }

    /**
     * Resolusi pengawas ujian berdasarkan ruangan (guru mapel KBM ruangan tsb atau wali ruangan untuk custom mapel)
     */
    public function resolvePengawasForRuangan($ruangan, $guruMapelRuanganMap = null, $guruMapelLevelMap = null)
    {
        if ($this->pengawas) {
            return $this->pengawas;
        }

        if (!$ruangan) {
            return null;
        }

        $isCustomMapel = !empty($this->nama_mata_pelajaran_custom) || empty($this->mata_pelajaran_id);
        if ($isCustomMapel) {
            return $ruangan->waliRuangan ?? ($ruangan->ustadz ?? null);
        }

        if ($guruMapelRuanganMap !== null) {
            $rKey = $this->mata_pelajaran_id . '_' . $ruangan->id;
            if (isset($guruMapelRuanganMap[$rKey])) {
                return $guruMapelRuanganMap[$rKey];
            }
        } else {
            $jp = \App\Models\JadwalPelajaran::with('ustadz')
                ->where('ruangan_id', $ruangan->id)
                ->where('mata_pelajaran_id', $this->mata_pelajaran_id)
                ->whereNotNull('ustadz_id')
                ->first();
            if ($jp && $jp->ustadz) {
                return $jp->ustadz;
            }
        }

        if ($guruMapelLevelMap !== null) {
            $lKey = $this->mata_pelajaran_id . '_' . $ruangan->level_id;
            if (isset($guruMapelLevelMap[$lKey])) {
                return $guruMapelLevelMap[$lKey];
            }
        }

        return $ruangan->waliRuangan ?? ($ruangan->ustadz ?? null);
    }
}
