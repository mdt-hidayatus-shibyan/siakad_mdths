<?php

namespace App\Services;

use App\Models\PengaturanTagihan;
use App\Models\TagihanMurid;
use App\Models\Ujian\DispensasiUjian;
use App\Models\Ujian\JadwalUjian;
use App\Models\Ujian\NilaiUjian;
use App\Models\Ujian\PengecualianUjian;
use Illuminate\Support\Facades\DB;

class NilaiUjianService
{
    /**
     * Hitung progres nilai masuk per ruangan
     */
    public function hitungProgresRuangan($ujianId, $daftarRuangan)
    {
        $ujian = \App\Models\Ujian\Ujian::find($ujianId);
        if ($ujian) {
            if ($ujian->tingkat_id) {
                $daftarRuangan = $daftarRuangan->filter(function ($r) use ($ujian) {
                    return $r->level && $r->level->tingkat_id == $ujian->tingkat_id;
                });
            }

            // Exclude kelas akhir dari IMDA 2 (karena kelas akhir melaksanakan IMNI)
            if (in_array($ujian->tipe_ujian, ['IMDA 2', 'IMDA 3'])) {
                $daftarRuangan = $daftarRuangan->reject(function ($r) {
                    return \App\Models\Ujian\Ujian::isKelasAkhir($r->level->nama_level ?? '');
                });
            }

            // Hanya sertakan kelas akhir untuk IMNI
            if ($ujian->tipe_ujian === 'IMNI') {
                $daftarRuangan = $daftarRuangan->filter(function ($r) {
                    return \App\Models\Ujian\Ujian::isKelasAkhir($r->level->nama_level ?? '');
                });
            }
        }

        $semuaJadwal = JadwalUjian::with('mataPelajaran')
            ->where('ujian_id', $ujianId)
            ->get()
            ->groupBy('level_id');

        $semuaNilaiMasuk = NilaiUjian::where('ujian_id', $ujianId)
            ->get()
            ->groupBy('ruangan_id');

        // Tarik massal ID murid yang dikecualikan (tidak mengikuti ujian) di agenda ujian ini
        $semuaPengecualianMuridIds = PengecualianUjian::where('ujian_id', $ujianId)
            ->pluck('murid_id')
            ->toArray();

        $dataProgres = collect();

        foreach ($daftarRuangan as $ruangan) {
            $totalMurid = $ruangan->murids_count;

            // Hitung murid yang dikecualikan di ruangan ini
            $muridIdsRuangan = $ruangan->murids()->where('murids.status', 'Aktif')->pluck('murids.id')->toArray();
            $jumlahTidakIkut = count(array_intersect($muridIdsRuangan, $semuaPengecualianMuridIds));
            $jumlahPeserta = max(0, $totalMurid - $jumlahTidakIkut);

            $jadwalLevelIni = $semuaJadwal->get($ruangan->level_id);
            $jumlahMapel = $jadwalLevelIni ? $jadwalLevelIni->count() : 0;

            // Target nilai dihitung dari peserta aktif yang wajib dinilai
            $targetNilai = $jumlahPeserta * $jumlahMapel;

            $nilaiRuanganIni = $semuaNilaiMasuk->get($ruangan->id);
            $totalDiinput = $nilaiRuanganIni ? $nilaiRuanganIni->count() : 0;
            $totalDipublish = $nilaiRuanganIni ? $nilaiRuanganIni->where('is_published', true)->count() : 0;

            $mapelKurang = [];
            if ($jadwalLevelIni && $jumlahPeserta > 0) {
                foreach ($jadwalLevelIni as $jadwal) {
                    $nilaiMapelIni = $nilaiRuanganIni ? $nilaiRuanganIni->where('jadwal_ujian_id', $jadwal->id)->count() : 0;

                    if ($nilaiMapelIni < $jumlahPeserta) {
                        $namaMapel = $jadwal->nama_mapel;
                        $mapelKurang[] = $namaMapel;
                    }
                }
            }

            $persentase = $targetNilai > 0 ? round(($totalDiinput / $targetNilai) * 100, 1) : ($jumlahMapel == 0 ? 0 : 100);
            if ($persentase > 100) $persentase = 100;

            $dataProgres->push((object)[
                'ruangan'           => $ruangan,
                'jumlah_murid'      => $totalMurid,
                'jumlah_peserta'    => $jumlahPeserta,
                'jumlah_tidak_ikut' => $jumlahTidakIkut,
                'jumlah_mapel'      => $jumlahMapel,
                'target_nilai'      => $targetNilai,
                'total_diinput'     => $totalDiinput,
                'total_dipublish'   => $totalDipublish,
                'persentase'        => $persentase,
                'mapel_kurang'      => $mapelKurang
            ]);
        }

        return $dataProgres;
    }

    /**
     * Evaluasi syarat administrasi (tunggakan, dispensasi & pengecualian) untuk murid
     */
    public function evaluasiSyaratAdmin($ujianTerpilih, $ruanganTerpilih, $murids)
    {
        $tipeUjian = $ujianTerpilih->tipe_ujian ?? 'IMDA';
        $tipeUpper = strtoupper(trim((string) $tipeUjian));
        $semesterUjian = $ujianTerpilih->semester_relasi;
        $namaSemester = $semesterUjian->nama_semester ?? '';
        $isSemester1 = str_contains($namaSemester, '1') || str_contains(strtolower($namaSemester), 'ganjil');
        $isImda1 = str_contains($tipeUpper, 'IMDA 1')
            || ($isSemester1 && !str_contains($tipeUpper, 'IMDA 2') && !str_contains($tipeUpper, 'IMDA 3'));

        $sem1Names = ['Syawal', 'Dzul Qadah', "Dzul Qa'dah", 'Dzul Hijjah', 'Muharram', 'Shafar'];
        $sem2Names = ['Rabiul Awal', 'Rabiul Tsani', 'Jumadal Ula', 'Jumadal Akhir', 'Rajab', 'Syaban', "Sya'ban"];

        $allBulanTahun = \App\Models\BulanHijriyah::where('tahun_pelajaran_id', $ujianTerpilih->tahun_pelajaran_id)
            ->orderBy('urutan', 'asc')
            ->get();

        $sem1SemesterModel = $isSemester1
            ? $semesterUjian
            : \App\Models\Semester::where('tahun_pelajaran_id', $ujianTerpilih->tahun_pelajaran_id)
                ->where(function ($q) {
                    $q->where('nama_semester', 'LIKE', '%1%')
                        ->orWhere('nama_semester', 'LIKE', '%Ganjil%');
                })
                ->first();

        if ($sem1SemesterModel && $sem1SemesterModel->tanggal_mulai && $sem1SemesterModel->tanggal_selesai) {
            $sem1BulanIds = $allBulanTahun->filter(function ($b) use ($sem1SemesterModel) {
                return $b->tanggal_selesai_masehi >= $sem1SemesterModel->tanggal_mulai
                    && $b->tanggal_mulai_masehi <= $sem1SemesterModel->tanggal_selesai;
            })->pluck('id')->toArray();
        } else {
            $sem1BulanIds = $allBulanTahun->filter(function ($b) use ($sem1Names) {
                foreach ($sem1Names as $n) {
                    if (stripos((string) $b->nama_bulan, $n) !== false) {
                        return true;
                    }
                }
                return false;
            })->pluck('id')->toArray();
        }

        $sem2BulanIds = $allBulanTahun->reject(function ($b) use ($sem1BulanIds) {
            return in_array($b->id, $sem1BulanIds);
        })->pluck('id')->toArray();

        // IMDA 1 cek Syawal s.d. Shafar; IMDA 2 cek Syawal s.d. Shafar dan Rabiul Awal s.d. Syaban
        $bulanIds = $isImda1
            ? $sem1BulanIds
            : array_values(array_unique(array_merge($sem1BulanIds, $sem2BulanIds)));

        $muridIds = $murids->pluck('id')->toArray();

        // 1. Tarik Pengecualian Ujian (Murid yang ditandai tidak mengikuti ujian)
        $pengecualianMap = PengecualianUjian::where('ujian_id', $ujianTerpilih->id)
            ->whereIn('murid_id', $muridIds)
            ->get()
            ->keyBy('murid_id');

        // 2. Tarik Dispensasi
        $dispensasiMuridIds = DispensasiUjian::where('ujian_id', $ujianTerpilih->id)
            ->whereIn('murid_id', $muridIds)
            ->pluck('murid_id')
            ->toArray();

        $pengaturanImda = PengaturanTagihan::where('tahun_pelajaran_id', $ujianTerpilih->tahun_pelajaran_id)
            ->where('level_id', $ruanganTerpilih->level_id)
            ->where('nama_tagihan', 'LIKE', '%' . $tipeUjian . '%')
            ->first();
        $jenis_tagihan_id = $pengaturanImda?->id;

        $imdaTagihanByMurid = $jenis_tagihan_id
            ? TagihanMurid::whereIn('murid_id', $muridIds)
                ->where('ruangan_id', $ruanganTerpilih->id)
                ->where('pengaturan_tagihan_id', $jenis_tagihan_id)
                ->get()
                ->groupBy('murid_id')
            : collect();

        $sppQuery = TagihanMurid::with('bulanHijriyah')
            ->whereIn('murid_id', $muridIds)
            ->where('ruangan_id', $ruanganTerpilih->id);

        if (!empty($bulanIds)) {
            $sppQuery->whereNotNull('bulan_hijriyah_id')
                ->whereIn('bulan_hijriyah_id', $bulanIds);
        } else {
            $bulanSemester = $isImda1
                ? ['Syawal', 'Dzul Qadah', 'Dzul Hijjah', 'Muharram', 'Shafar']
                : ['Syawal', 'Dzul Qadah', 'Dzul Hijjah', 'Muharram', 'Shafar', 'Rabiul Awal', 'Rabiul Tsani', 'Jumadal Ula', 'Jumadal Akhir', 'Rajab', 'Syaban'];
            $sppQuery->where(function ($q) use ($bulanSemester) {
                foreach ($bulanSemester as $bulan) {
                    $q->orWhere('nama_tagihan_spesifik', 'like', "%SPP $bulan%")
                        ->orWhere('nama_tagihan_spesifik', 'like', "%Syahriyah $bulan%");
                }
            });
        }

        $sppAllByMurid = $sppQuery->get()->groupBy('murid_id');

        foreach ($murids as $murid) {
            $muridImdaTags = $imdaTagihanByMurid->get($murid->id, collect());
            $imdaTerbit = $muridImdaTags->isNotEmpty();
            $imdaLunasRow = $muridImdaTags->first(function ($t) {
                return in_array($t->status_bayar, ['Lunas', 'Bebas/Gratis', 'Ditanggung Donatur']);
            });
            $imdaLunas = $imdaLunasRow !== null;

            if ($imdaLunas) {
                $imdaStatus = $imdaLunasRow->status_bayar;
                $tunggakanImdaNominal = 0;
            } elseif ($imdaTerbit) {
                $belumImda = $muridImdaTags->where('status_bayar', 'Belum Lunas');
                $imdaStatus = 'Belum Lunas';
                $tunggakanImdaNominal = (int) $belumImda->sum('nominal_tagihan');
            } else {
                $imdaStatus = 'Belum Terbit';
                $tunggakanImdaNominal = 0;
            }

            $muridAllSpp = $sppAllByMurid->get($murid->id, collect());
            $sppTerbit = $muridAllSpp->isNotEmpty();
            $muridSppMenunggak = $muridAllSpp->where('status_bayar', 'Belum Lunas')
                ->sortBy(fn($t) => $t->bulanHijriyah?->urutan ?? 999)
                ->values();
            $sppMenunggak = $muridSppMenunggak->isNotEmpty();
            $tunggakanSppNominal = (int) $muridSppMenunggak->sum('nominal_tagihan');
            $tunggakanSppBulanList = $muridSppMenunggak->map(function ($t) {
                if ($t->bulanHijriyah?->nama_bulan) {
                    return $t->bulanHijriyah->nama_bulan;
                }
                return trim(str_ireplace(['SPP ', 'Syahriyah '], '', (string) $t->nama_tagihan_spesifik));
            })->filter()->values()->toArray();

            $murid->imda_terbit = $imdaTerbit;
            $murid->imda_lunas = $imdaLunas;
            $murid->imda_label = $tipeUjian;
            $murid->imda_status = $imdaStatus;
            $murid->tunggakan_imda_nominal = $tunggakanImdaNominal;
            $murid->spp_terbit = $sppTerbit;
            $murid->spp_menunggak = $sppMenunggak;
            $murid->tunggakan_spp_nominal = $tunggakanSppNominal;
            $murid->tunggakan_spp_bulan_count = $muridSppMenunggak->count();
            $murid->tunggakan_spp_bulan = $tunggakanSppBulanList;

            $pengecualian = $pengecualianMap->get($murid->id);

            if ($pengecualian) {
                $murid->tidak_ikut_ujian = true;
                $murid->alasan_tidak_ikut = $pengecualian->alasan ?: 'Tidak Mengikuti Ujian';
                $murid->is_locked = true;
                $murid->lock_reason = 'Tidak Mengikuti Ujian (' . ($pengecualian->alasan ?: 'Izin/Berhalangan') . ')';
                continue;
            }

            $murid->tidak_ikut_ujian = false;
            $murid->alasan_tidak_ikut = null;

            $hasDispensasi = in_array($murid->id, $dispensasiMuridIds);

            if ($hasDispensasi) {
                $murid->is_locked = false;
                $murid->lock_reason = 'Mendapat Dispensasi / Izin';
            } else {
                if (!$imdaLunas || $sppMenunggak) {
                    $murid->is_locked = true;
                    $alasan = [];
                    if (!$imdaLunas) $alasan[] = 'Iuran Ujian (' . $tipeUjian . ')';
                    if ($sppMenunggak) {
                        if ($isImda1) {
                            $alasan[] = 'SPP Semester 1';
                        } else {
                            $hasSem1Tunggakan = $muridSppMenunggak->contains(function ($t) use ($sem1BulanIds, $sem1Names) {
                                if ($t->bulan_hijriyah_id && !empty($sem1BulanIds)) {
                                    return in_array($t->bulan_hijriyah_id, $sem1BulanIds);
                                }
                                foreach ($sem1Names as $n) {
                                    if (stripos((string) $t->nama_tagihan_spesifik, $n) !== false) {
                                        return true;
                                    }
                                }
                                return false;
                            });
                            $hasSem2Tunggakan = $muridSppMenunggak->contains(function ($t) use ($sem2BulanIds, $sem2Names) {
                                if ($t->bulan_hijriyah_id && !empty($sem2BulanIds)) {
                                    return in_array($t->bulan_hijriyah_id, $sem2BulanIds);
                                }
                                foreach ($sem2Names as $n) {
                                    if (stripos((string) $t->nama_tagihan_spesifik, $n) !== false) {
                                        return true;
                                    }
                                }
                                return false;
                            });

                            if ($hasSem1Tunggakan && $hasSem2Tunggakan) {
                                $alasan[] = 'SPP (Sem 1 & Sem 2)';
                            } elseif ($hasSem1Tunggakan) {
                                $alasan[] = 'SPP (Tunggakan Sem 1)';
                            } else {
                                $alasan[] = 'SPP Semester';
                            }
                        }
                    }
                    $murid->lock_reason = 'Tunggakan: ' . implode(' & ', $alasan);
                } else {
                    $murid->is_locked = false;
                    $murid->lock_reason = 'Lunas Administrasi';
                }
            }
        }

        return $murids;
    }

    /**
     * Simpan / update nilai leger secara massal
     */
    public function simpanNilaiLeger($ruanganId, $ujianId, array $dataNilai, $aksi, $userId)
    {
        $isPublished = ($aksi === 'publish');

        return DB::transaction(function () use ($ruanganId, $ujianId, $dataNilai, $isPublished, $userId) {
            foreach ($dataNilai as $muridId => $jadwalData) {
                foreach ($jadwalData as $jadwalId => $nilai) {
                    if ($nilai !== null && $nilai !== '') {
                        NilaiUjian::updateOrCreate(
                            [
                                'ujian_id'        => $ujianId,
                                'ruangan_id'      => $ruanganId,
                                'jadwal_ujian_id' => $jadwalId,
                                'murid_id'        => $muridId,
                            ],
                            [
                                'nilai'        => $nilai,
                                'is_published' => $isPublished,
                                'diinput_oleh' => $userId,
                            ]
                        );
                    } else {
                        // Jika kotak nilai dikosongkan, hapus rekaman nilai lama
                        NilaiUjian::where([
                            'ujian_id'        => $ujianId,
                            'ruangan_id'      => $ruanganId,
                            'jadwal_ujian_id' => $jadwalId,
                            'murid_id'        => $muridId,
                        ])->delete();
                    }
                }
            }

            return $isPublished;
        });
    }
}
