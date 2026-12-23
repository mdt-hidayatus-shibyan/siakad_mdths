<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        Laporan_Pembayaran_SPMB_{{ $tahunTerpilih ? str_replace(['/', ' '], '_', $tahunTerpilih->nama_hijriyah) : 'Semua' }}
    </title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Lexend:wght@300;400;500;600;700;800&display=swap"
        rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>

    <style>
        @media print {
            @page {
                size: A4 landscape;
                margin: 10mm 12mm;
            }

            body {
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
                background: #fff !important;
            }

            .no-print {
                display: none !important;
            }

            .page-sheet {
                margin: 0 !important;
                padding: 0 !important;
                box-shadow: none !important;
                max-width: 100% !important;
                min-height: auto !important;
            }
        }

        body {
            font-family: 'Lexend', sans-serif;
            background: #e2e8f0;
            color: #0f172a;
        }

        .page-sheet {
            background: #ffffff;
            max-width: 29.7cm;
            min-height: 21cm;
            margin: 6mm auto;
            padding: 1cm 1.2cm;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .header-wrapper {
            display: flex;
            align-items: center;
            justify-content: space-between;
            border-bottom: 3px solid #000;
            padding-bottom: 6px;
            margin-bottom: 2px;
        }

        .kop-kiri img {
            max-height: 85px;
            width: auto;
            object-fit: contain;
        }

        .garis-ganda {
            border-bottom: 1px solid #000;
            margin-bottom: 14px;
        }

        table.report-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 9pt;
        }

        table.report-table th,
        table.report-table td {
            border: 1px solid #cbd5e1;
            padding: 5px 7px;
            vertical-align: top;
        }

        table.report-table th {
            background: #0F3D36;
            color: #ffffff;
            font-weight: 700;
            text-transform: uppercase;
            font-size: 8pt;
            letter-spacing: 0.03em;
        }

        table.report-table tbody tr:nth-child(even) {
            background: #f8fafc;
        }

        .badge {
            display: inline-block;
            padding: 1.5px 7px;
            border-radius: 999px;
            font-size: 7.5pt;
            font-weight: 700;
            text-transform: uppercase;
        }

        .badge-lunas {
            background: #dcfce7;
            color: #166534;
            border: 1px solid #86efac;
        }

        .badge-belum {
            background: #fef3c7;
            color: #92400e;
            border: 1px solid #fcd34d;
        }

        .badge-gratis {
            background: #e0f2fe;
            color: #075985;
            border: 1px solid #7dd3fc;
        }
    </style>
</head>

<body>
    <!-- Tombol Kontrol Cetak -->
    <div class="no-print fixed top-4 right-4 flex gap-2 z-50">
        <button onclick="window.close()"
            class="px-4 py-2 bg-slate-600 text-white rounded-lg font-bold shadow hover:bg-slate-700 text-xs">
            Tutup
        </button>
        <button onclick="window.print()"
            class="px-4 py-2 bg-[#0F3D36] text-white rounded-lg font-bold shadow hover:bg-[#0a2e28] text-xs">
            Cetak Laporan (A4 Landscape)
        </button>
    </div>

    <div class="page-sheet">
        <!-- Kop Surat Resmi -->
        <div class="header-wrapper">
            <div class="kop-kiri">
                <img src="{{ asset(getSetting('kop_logo')) }}" alt="Kop Surat Madrasah">
            </div>
            <div class="text-right text-[9pt] text-slate-600">
                <div class="font-bold text-slate-900">LAPORAN KEUANGAN SPMB</div>
                <div>Dicetak: {{ now()->translatedFormat('d F Y, H:i') }} WIB</div>
            </div>
        </div>
        <div class="garis-ganda"></div>

        <!-- Judul Laporan -->
        <div class="text-center mb-4">
            <h1 class="text-[13pt] font-extrabold uppercase tracking-wide">
                LAPORAN PEMBAYARAN PENDAFTARAN MURID BARU (SPMB)
            </h1>
            <p class="text-[10pt] font-semibold text-slate-700">
                Tahun Pelajaran: {{ $tahunTerpilih->nama_hijriyah ?? '-' }} ({{ $tahunTerpilih->nama_masehi ?? '-' }})
            </p>
            <p class="text-[8.5pt] text-slate-500 mt-0.5">
                Filter: Status Bayar <strong>{{ $statusPembayaran }}</strong> •
                Status Pendaftaran <strong>{{ $statusPendaftaran }}</strong>
                @if ($levelId)
                    • Jenjang <strong>{{ $levels->firstWhere('id', (int) $levelId)?->nama_level ?? '-' }}</strong>
                @endif
                @if ($search)
                    • Pencarian "<strong>{{ $search }}</strong>"
                @endif
            </p>
        </div>

        <!-- Ringkasan KPI -->
        <div class="grid grid-cols-4 gap-3 mb-4 text-[9pt]">
            <div class="border border-slate-300 rounded-lg p-2.5 bg-slate-50">
                <div class="text-[7.5pt] font-bold uppercase text-slate-500">Total Target SPMB</div>
                <div class="text-[12pt] font-extrabold font-mono text-slate-900">
                    Rp {{ number_format($summary['total_target'], 0, ',', '.') }}
                </div>
                <div class="text-[8pt] text-slate-600">{{ $summary['total_aktif'] }} pendaftar aktif ({{ number_format($summary['persentase_lunas'], 1) }}%)</div>
            </div>
            <div class="border border-emerald-300 rounded-lg p-2.5 bg-emerald-50">
                <div class="text-[7.5pt] font-bold uppercase text-emerald-700">Terkumpul (Lunas)</div>
                <div class="text-[12pt] font-extrabold font-mono text-emerald-800">
                    Rp {{ number_format($summary['nominal_lunas'], 0, ',', '.') }}
                </div>
                <div class="text-[8pt] text-emerald-700">{{ $summary['jumlah_lunas'] }} pendaftar lunas</div>
            </div>
            <div class="border border-amber-300 rounded-lg p-2.5 bg-amber-50">
                <div class="text-[7.5pt] font-bold uppercase text-amber-700">Belum Lunas (Piutang)</div>
                <div class="text-[12pt] font-extrabold font-mono text-amber-800">
                    Rp {{ number_format($summary['nominal_belum_lunas'], 0, ',', '.') }}
                </div>
                <div class="text-[8pt] text-amber-700">{{ $summary['jumlah_belum_lunas'] }} belum membayar</div>
            </div>
            <div class="border border-sky-300 rounded-lg p-2.5 bg-sky-50">
                <div class="text-[7.5pt] font-bold uppercase text-sky-700">Gratis & Ditolak</div>
                <div class="text-[12pt] font-extrabold font-mono text-sky-800">
                    {{ $summary['jumlah_gratis'] }} Gratis
                </div>
                <div class="text-[8pt] text-slate-600">{{ $summary['total_ditolak'] }} ditolak • {{ $summary['total_pendaftar'] }} total daftar</div>
            </div>
        </div>

        <!-- Rekap Per Level -->
        @if ($rekapLevel->isNotEmpty())
            <div class="mb-4">
                <div class="text-[9pt] font-bold uppercase text-slate-800 mb-1.5">A. Rekapitulasi Per Jenjang / Level</div>
                <table class="report-table">
                    <thead>
                        <tr>
                            <th class="text-left">Jenjang / Level</th>
                            <th class="text-center w-20">Pendaftar</th>
                            <th class="text-center w-16">Lunas</th>
                            <th class="text-center w-24">Belum Lunas</th>
                            <th class="text-center w-16">Gratis</th>
                            <th class="text-right w-32">Terkumpul</th>
                            <th class="text-right w-32">Sisa Piutang</th>
                            <th class="text-right w-20">Capaian</th>
                        </tr>
                    </thead>
                    <tbody>
                        @foreach ($rekapLevel as $rk)
                            <tr>
                                <td class="font-semibold">{{ $rk['nama_level'] }} {{ $rk['nama_tingkat'] ? '(' . $rk['nama_tingkat'] . ')' : '' }}</td>
                                <td class="text-center font-mono">{{ $rk['total'] }}</td>
                                <td class="text-center font-mono font-bold text-emerald-700">{{ $rk['lunas'] }}</td>
                                <td class="text-center font-mono font-bold text-amber-700">{{ $rk['belum_lunas'] }}</td>
                                <td class="text-center font-mono text-sky-700">{{ $rk['gratis'] }}</td>
                                <td class="text-right font-mono font-bold text-emerald-700">Rp {{ number_format($rk['terkumpul'], 0, ',', '.') }}</td>
                                <td class="text-right font-mono text-amber-700">Rp {{ number_format($rk['piutang'], 0, ',', '.') }}</td>
                                <td class="text-right font-mono font-bold">{{ number_format($rk['persen'], 1) }}%</td>
                            </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        @endif

        <!-- Tabel Rincian Pendaftar -->
        <div class="mb-6">
            <div class="text-[9pt] font-bold uppercase text-slate-800 mb-1.5">B. Rincian Pembayaran Calon Murid ({{ $rowsAll->count() }} Data)</div>
            <table class="report-table">
                <thead>
                    <tr>
                        <th class="text-center w-8">No</th>
                        <th class="text-left w-32">No. Pendaftaran</th>
                        <th class="text-left">Nama Calon Murid & NISM</th>
                        <th class="text-left">Wali & Kampung</th>
                        <th class="text-left w-24">Jenjang</th>
                        <th class="text-center w-24">Status Daftar</th>
                        <th class="text-right w-28">Nominal</th>
                        <th class="text-center w-24">Status Bayar</th>
                        <th class="text-left w-40">No. Kwitansi & Tgl Bayar</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse ($rowsAll as $idx => $item)
                        @php
                            $row = $item['pendaftaran'];
                            $sb = $item['status_pembayaran'];
                        @endphp
                        <tr>
                            <td class="text-center font-mono">{{ $idx + 1 }}</td>
                            <td class="font-mono font-bold text-[8.5pt]">{{ $row->nomor_pendaftaran }}</td>
                            <td>
                                <div class="font-bold uppercase">{{ $row->nama_lengkap }}</div>
                                <div class="text-[8pt] text-slate-500 font-mono">
                                    NISM: {{ $row->nism_diberikan ?? '-' }} • {{ $row->jenis_kelamin }}
                                </div>
                            </td>
                            <td>
                                <div class="font-semibold">{{ $row->waliMurid->nama_kepala_keluarga ?? '-' }}</div>
                                <div class="text-[8pt] text-slate-500">{{ $row->waliMurid->kampung->nama_kampung ?? '-' }}</div>
                            </td>
                            <td>{{ $row->level->nama_level ?? '-' }}</td>
                            <td class="text-center text-[8pt] font-semibold">{{ $row->status_pendaftaran }}</td>
                            <td class="text-right font-mono font-bold">
                                Rp {{ number_format($item['nominal_efektif'], 0, ',', '.') }}
                            </td>
                            <td class="text-center">
                                <span class="badge {{ $sb === 'Lunas' ? 'badge-lunas' : ($sb === 'Gratis' ? 'badge-gratis' : 'badge-belum') }}">
                                    {{ $sb }}
                                </span>
                            </td>
                            <td class="text-[8pt]">
                                @if ($item['no_transaksi'])
                                    <div class="font-mono font-bold">{{ $item['no_transaksi'] }}</div>
                                    <div class="text-slate-500">
                                        {{ $item['tanggal_bayar'] ? \Carbon\Carbon::parse($item['tanggal_bayar'])->format('d/m/Y H:i') : '-' }}
                                        ({{ $item['metode_pembayaran'] ?? 'Tunai' }})
                                    </div>
                                @elseif ($sb === 'Lunas')
                                    <div class="font-semibold text-emerald-700">Lunas (Verifikasi SPMB)</div>
                                    <div class="text-slate-500">
                                        {{ $item['tanggal_bayar'] ? \Carbon\Carbon::parse($item['tanggal_bayar'])->format('d/m/Y') : '-' }}
                                    </div>
                                @else
                                    <span class="text-slate-400">-</span>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td colspan="9" class="text-center py-6 text-slate-400 italic">
                                Tidak ada data pendaftar untuk filter ini.
                            </td>
                        </tr>
                    @endforelse
                </tbody>
                <tfoot>
                    <tr class="bg-slate-100 font-extrabold">
                        <td colspan="6" class="text-right uppercase text-[8.5pt]">
                            Total (Terkumpul: Rp {{ number_format($filteredSummary['terbayar'], 0, ',', '.') }} • Sisa: Rp {{ number_format($filteredSummary['piutang'], 0, ',', '.') }})
                        </td>
                        <td class="text-right font-mono text-[9.5pt]">
                            Rp {{ number_format($filteredSummary['target'], 0, ',', '.') }}
                        </td>
                        <td colspan="2" class="text-center text-[8pt] text-slate-600">
                            {{ $filteredSummary['count'] }} Pendaftar
                        </td>
                    </tr>
                </tfoot>
            </table>
        </div>

        <!-- Tanda Tangan Resmi -->
        <table class="w-full text-center mt-6 text-[9.5pt]" style="table-layout: fixed; page-break-inside: avoid;">
            <tr>
                <td class="w-1/2 align-top">
                    <p class="mb-0.5">Mengetahui,</p>
                    <p class="font-bold">Pengasuh Madrasah</p>
                </td>
                <td class="w-1/2 align-top">
                    <p class="mb-0.5">Bangkalan, {{ now()->translatedFormat('d F Y') }}</p>
                    <p class="font-bold">Kepala Administrator</p>
                </td>
            </tr>
            <tr>
                <td class="py-2">
                    <div class="flex justify-center">
                        @if (!empty($pengasuh?->id))
                            {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(58)->generate(
                                URL::signedRoute('profil.publik', ['tipe' => 'pengurus', 'id' => $pengasuh->id]),
                            ) !!}
                        @else
                            <div style="height: 58px;"></div>
                        @endif
                    </div>
                </td>
                <td class="py-2">
                    <div class="flex justify-center">
                        @if (!empty($kepalaAdmin?->id))
                            {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(58)->generate(
                                URL::signedRoute('profil.publik', ['tipe' => 'administrator', 'id' => $kepalaAdmin->id]),
                            ) !!}
                        @else
                            <div style="height: 58px;"></div>
                        @endif
                    </div>
                </td>
            </tr>
            <tr>
                <td>
                    <p class="font-bold underline">{{ $pengasuh->anggota->nama_lengkap ?? 'Pengasuh Madrasah' }}</p>
                </td>
                <td>
                    <p class="font-bold underline">{{ $kepalaAdmin->nama_lengkap ?? 'Kepala Administrator' }}</p>
                </td>
            </tr>
        </table>
    </div>
</body>

</html>
