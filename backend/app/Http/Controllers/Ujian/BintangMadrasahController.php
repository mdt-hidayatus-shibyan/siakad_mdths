<?php

namespace App\Http\Controllers\Ujian;

use App\Http\Controllers\Controller;
use App\Models\Murid;
use App\Models\PresensiKegiatanMurid;
use App\Models\PresensiMurid;
use App\Models\Semester;
use App\Models\TahunPelajaran;
use App\Models\Ujian\NilaiUjian;
use App\Models\Ujian\PengecualianUjian;
use App\Models\Ujian\Ujian;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BintangMadrasahController extends Controller
{
    /**
     * TAMPILKAN HALAMAN BINTANG MADRASAH (BEST OF THE BEST TAHUNAN)
     */
    public function index(Request $request)
    {
        $daftarTahun = TahunPelajaran::orderBy('id', 'asc')->get();
        $tahunPelajaranId = $request->tahun_id
            ?? TahunPelajaran::where('is_active', true)->value('id')
            ?? $daftarTahun->first()?->id;

        // Ambil seluruh ujian IMDA 1, IMDA 2, dan IMNI (IMNI-TPQ/IBT/TSA) pada tahun terpilih
        $ujiansImda1 = Ujian::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->where('tipe_ujian', 'IMDA 1')
            ->get();
        $ujiansImda2 = Ujian::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->where('tipe_ujian', 'IMDA 2')
            ->get();
        $ujiansImni = Ujian::where('tahun_pelajaran_id', $tahunPelajaranId)
            ->where('tipe_ujian', 'IMNI')
            ->get();

        $bintangMadrasah = collect();

        // Syarat Pertama: IMDA 1 dan minimal satu ujian akhir (IMDA 2 atau IMNI) harus ada
        if ($ujiansImda1->isNotEmpty() && ($ujiansImda2->isNotEmpty() || $ujiansImni->isNotEmpty())) {

            // HELPER: Mencari ID Murid Juara 1 di tiap ruangan pada suatu Ujian (hanya murid aktif & tidak dikecualikan)
            $getJuara1PerRuangan = function (int $ujianId) {
                $pengecualianMuridIds = PengecualianUjian::where('ujian_id', $ujianId)->pluck('murid_id');

                $semuaNilai = NilaiUjian::where('ujian_id', $ujianId)
                    ->whereNotIn('murid_id', $pengecualianMuridIds)
                    ->whereHas('murid', function ($query) {
                        $query->where('status', 'Aktif');
                    })
                    ->get();

                $juara1Ids = collect();

                foreach ($semuaNilai->groupBy('ruangan_id') as $nilaiPerRuang) {
                    $rekapMurid = collect();
                    foreach ($nilaiPerRuang->groupBy('murid_id') as $muridId => $nilais) {
                        $rekapMurid->push((object) [
                            'murid_id' => $muridId,
                            'total_nilai' => $nilais->sum('nilai'),
                        ]);
                    }

                    $topTotal = $rekapMurid->max('total_nilai');
                    if ($topTotal !== null) {
                        foreach ($rekapMurid->where('total_nilai', $topTotal) as $juara1) {
                            $juara1Ids->push($juara1->murid_id);
                        }
                    }
                }

                return $juara1Ids->unique();
            };

            $juara1Imda1 = collect();
            foreach ($ujiansImda1 as $u) {
                $juara1Imda1 = $juara1Imda1->merge($getJuara1PerRuangan($u->id));
            }
            $juara1Imda1 = $juara1Imda1->unique();

            $juara1Imda2 = collect();
            foreach ($ujiansImda2 as $u) {
                $juara1Imda2 = $juara1Imda2->merge($getJuara1PerRuangan($u->id));
            }

            $juara1Imni = collect();
            foreach ($ujiansImni as $u) {
                $juara1Imni = $juara1Imni->merge($getJuara1PerRuangan($u->id));
            }

            // Gabungkan juara semester akhir: IMDA 2 (ruangan reguler) + IMNI (ruangan kelas akhir)
            $juara1SemesterAkhir = $juara1Imda2->merge($juara1Imni)->unique();

            // SYARAT 1: Murid yang Juara 1 di IMDA 1 DAN Juara 1 di Ujian Semester Akhir (IMDA 2 / IMNI)
            $kandidatMuridIds = $juara1Imda1->intersect($juara1SemesterAkhir)->values();
            $kandidatArrayIds = $kandidatMuridIds->toArray();

            if (!empty($kandidatArrayIds)) {
                // 1. Pre-fetch Data Murid Aktif
                $muridsMap = Murid::whereIn('id', $kandidatArrayIds)
                    ->where('status', 'Aktif')
                    ->get()
                    ->keyBy('id');

                // 2. Pre-fetch Ruangan lewat tabel pivot
                $penempatansMap = DB::table('murid_ruangans')
                    ->join('ruangans', 'murid_ruangans.ruangan_id', '=', 'ruangans.id')
                    ->leftJoin('levels', 'ruangans.level_id', '=', 'levels.id')
                    ->whereIn('murid_ruangans.murid_id', $kandidatArrayIds)
                    ->where('murid_ruangans.tahun_pelajaran_id', $tahunPelajaranId)
                    ->select('murid_ruangans.murid_id', 'ruangans.nama_ruangan', 'levels.nama_level')
                    ->get()
                    ->keyBy('murid_id');

                // 3. Pre-fetch Nilai Rata-rata Gabungan (IMDA 1 + IMDA 2 / IMNI)
                $imda1Ids = $ujiansImda1->pluck('id')->all();
                $imniIds = $ujiansImni->pluck('id')->all();
                $akhirIds = $ujiansImda2->pluck('id')
                    ->merge($ujiansImni->pluck('id'))
                    ->unique()
                    ->values()
                    ->all();

                $ujianIds = $ujiansImda1->pluck('id')
                    ->merge($ujiansImda2->pluck('id'))
                    ->merge($ujiansImni->pluck('id'))
                    ->unique()
                    ->values()
                    ->toArray();

                $nilaiKandidatMap = NilaiUjian::whereIn('ujian_id', $ujianIds)
                    ->whereIn('murid_id', $kandidatArrayIds)
                    ->get()
                    ->groupBy('murid_id');

                // 4. Pre-fetch Jumlah Kealpaan (Presensi KBM + Kegiatan)
                $semesterIds = Semester::where('tahun_pelajaran_id', $tahunPelajaranId)->pluck('id');

                $alpaKbmMap = PresensiMurid::whereIn('murid_id', $kandidatArrayIds)
                    ->where(function ($q) use ($semesterIds, $tahunPelajaranId) {
                        $q->whereHas('jadwalPelajaran.ruangan', fn($r) => $r->where('tahun_pelajaran_id', $tahunPelajaranId));
                        if ($semesterIds->isNotEmpty()) {
                            $q->orWhereIn('semester_id', $semesterIds);
                        }
                    })
                    ->whereIn('status', ['Alpha', 'Alpa'])
                    ->selectRaw('murid_id, count(*) as total')
                    ->groupBy('murid_id')
                    ->pluck('total', 'murid_id');

                $alpaKegiatanMap = PresensiKegiatanMurid::whereIn('murid_id', $kandidatArrayIds)
                    ->whereIn('status', ['Alpha', 'Alpa'])
                    ->whereHas('ruangan', fn($r) => $r->where('tahun_pelajaran_id', $tahunPelajaranId))
                    ->selectRaw('murid_id, count(*) as total')
                    ->groupBy('murid_id')
                    ->pluck('total', 'murid_id');

                // 5. Pre-fetch Poin Pelanggaran (kolom poin berada di referensi_pelanggarans)
                $poinPelanggaranMap = DB::table('pelanggaran_murids')
                    ->leftJoin('referensi_pelanggarans', 'pelanggaran_murids.referensi_pelanggaran_id', '=', 'referensi_pelanggarans.id')
                    ->whereIn('pelanggaran_murids.murid_id', $kandidatArrayIds)
                    ->where('pelanggaran_murids.tahun_pelajaran_id', $tahunPelajaranId)
                    ->selectRaw('pelanggaran_murids.murid_id, COALESCE(SUM(referensi_pelanggarans.poin), 0) as total_poin')
                    ->groupBy('pelanggaran_murids.murid_id')
                    ->pluck('total_poin', 'murid_id');

                foreach ($kandidatMuridIds as $muridId) {
                    $murid = $muridsMap->get($muridId);
                    if (!$murid) {
                        continue;
                    }

                    $penempatan = $penempatansMap->get($muridId);
                    $ruanganNama = $penempatan ? $penempatan->nama_ruangan : '-';
                    $levelNama = $penempatan ? $penempatan->nama_level : '-';

                    $nilaiKandidat = $nilaiKandidatMap->get($muridId, collect());
                    $rataRata = $nilaiKandidat->count() > 0 ? round($nilaiKandidat->sum('nilai') / $nilaiKandidat->count(), 2) : 0;

                    $nilaiImda1 = $nilaiKandidat->whereIn('ujian_id', $imda1Ids);
                    $rataImda1 = $nilaiImda1->count() > 0 ? round($nilaiImda1->sum('nilai') / $nilaiImda1->count(), 2) : 0;

                    $nilaiAkhir = $nilaiKandidat->whereIn('ujian_id', $akhirIds);
                    $rataAkhir = $nilaiAkhir->count() > 0 ? round($nilaiAkhir->sum('nilai') / $nilaiAkhir->count(), 2) : 0;
                    $ujianAkhirLabel = $nilaiAkhir->whereIn('ujian_id', $imniIds)->isNotEmpty() ? 'IMNI' : 'IMDA 2';

                    $jumlahAlpa = (int) $alpaKbmMap->get($muridId, 0) + (int) $alpaKegiatanMap->get($muridId, 0);
                    $poinPelanggaran = (int) $poinPelanggaranMap->get($muridId, 0);

                    $bintangMadrasah->push((object) [
                        'murid' => $murid,
                        'ruangan_nama' => $ruanganNama,
                        'level_nama' => $levelNama,
                        'rata_imda1' => $rataImda1,
                        'rata_akhir' => $rataAkhir,
                        'ujian_akhir_label' => $ujianAkhirLabel,
                        'rata_rata' => $rataRata,
                        'jumlah_alpa' => $jumlahAlpa,
                        'poin_pelanggaran' => $poinPelanggaran,
                    ]);
                }
            }

            // ==========================================================
            // PENGURUTAN BERTINGKAT (MULTI-LEVEL SORTING) - TAMPILKAN SEMUA
            // ==========================================================
            $bintangMadrasah = $bintangMadrasah->sortBy([
                ['rata_rata', 'desc'],        // Prioritas 1: Rata-rata Tertinggi
                ['jumlah_alpa', 'asc'],       // Prioritas 2: Alpa Terendah (asc = terkecil)
                ['poin_pelanggaran', 'asc'],  // Prioritas 3: Poin Pelanggaran Terendah (asc = terkecil)
            ])->values()->map(function ($item, $idx) {
                $item->peringkat = $idx + 1;
                return $item;
            });
        }

        return view('bintang-madrasah.index', compact('daftarTahun', 'tahunPelajaranId', 'bintangMadrasah'));
    }
}
