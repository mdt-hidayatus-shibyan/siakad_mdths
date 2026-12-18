<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Leger Pembayaran SPP{{ $ruanganTerpilih ? ' - ' . $ruanganTerpilih->nama_ruangan : '' }}</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
        rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        @media print {
            @page {
                margin: 0.9cm 0.9cm;
                size: A4 landscape;
            }

            body {
                background: #fff !important;
                margin: 0 !important;
                padding: 0 !important;
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }

            .no-print {
                display: none !important;
            }

            .sheet {
                margin: 0 !important;
                padding: 0 !important;
                box-shadow: none !important;
                max-width: 100% !important;
                min-height: auto !important;
                page-break-after: always;
            }

            .sheet:last-of-type {
                page-break-after: auto;
            }

            .data-table tr {
                page-break-inside: avoid;
            }
        }

        body {
            font-family: "Plus Jakarta Sans", Helvetica, Arial, sans-serif;
            background: #e2e8f0;
            color: #1e293b;
            font-size: 10px;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
        }

        .sheet {
            background: #fff;
            max-width: 29.7cm;
            min-height: 21cm;
            margin: 16px auto 24px auto;
            padding: 0.9cm 1cm;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .kop-surat {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 3px solid #0f172a;
            padding-bottom: 8px;
            margin-bottom: 3px;
            gap: 14px;
        }

        .garis-ganda {
            border-bottom: 1px solid #0f172a;
            margin-bottom: 12px;
        }

        .kop-logo {
            max-width: 100%;
            max-height: 82px;
            object-fit: contain;
        }

        .kop-right {
            text-align: right;
            line-height: 1.4;
        }

        .kop-right h1 {
            margin: 0;
            font-size: 13.5px;
            font-weight: 800;
            color: #0f172a;
            text-transform: uppercase;
        }

        .kop-right p {
            margin: 2px 0 0 0;
            font-size: 9.5px;
            color: #475569;
        }

        .kpi-strip {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 8px;
            margin-bottom: 10px;
        }

        .kpi-box {
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            padding: 6px 9px;
            background: #f8fafc;
        }

        .kpi-box .label {
            font-size: 8px;
            font-weight: 700;
            text-transform: uppercase;
            color: #64748b;
        }

        .kpi-box .value {
            font-size: 12px;
            font-weight: 800;
            color: #0f172a;
            margin-top: 1px;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 10px;
            font-size: 9px;
        }

        .data-table th {
            background: #f1f5f9;
            color: #334155;
            font-weight: 800;
            text-transform: uppercase;
            padding: 5px 4px;
            border: 1px solid #cbd5e1;
            font-size: 8px;
            text-align: center;
        }

        .data-table th.col-active {
            background: #d1fae5;
            color: #065f46;
            border-color: #6ee7b7;
        }

        .data-table td {
            padding: 4.5px 4px;
            border: 1px solid #cbd5e1;
            vertical-align: middle;
        }

        .data-table tbody tr:nth-child(even) {
            background: #f8fafc;
        }

        .data-table tfoot td {
            background: #e2e8f0;
            font-weight: 800;
            color: #0f172a;
            border: 1px solid #94a3b8;
            padding: 5px 4px;
        }

        .badge-lunas {
            display: inline-block;
            padding: 1px 5px;
            border-radius: 4px;
            background: #dcfce7;
            color: #15803d;
            font-weight: 800;
            font-size: 8.5px;
        }

        .badge-donatur {
            display: inline-block;
            padding: 1px 4px;
            border-radius: 4px;
            background: #f3e8ff;
            color: #7e22ce;
            font-weight: 800;
            font-size: 7.5px;
        }

        .badge-belum {
            display: inline-block;
            padding: 1px 5px;
            border-radius: 4px;
            background: #ffe4e6;
            color: #be123c;
            font-weight: 800;
            font-size: 8.5px;
        }

        .badge-kosong {
            color: #94a3b8;
            font-weight: 700;
        }

        .legend-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            align-items: center;
            font-size: 8.5px;
            color: #475569;
            margin-bottom: 12px;
        }

        .signature-table {
            width: 100%;
            margin-top: 14px;
            page-break-inside: avoid;
        }

        .signature-table td {
            text-align: center;
            vertical-align: top;
        }
    </style>
</head>

<body>
    <div
        class="no-print sticky top-0 z-50 flex flex-wrap justify-center items-center py-3 px-4 bg-slate-900 text-white gap-3 border-b shadow-md">
        <div
            class="px-3 py-1.5 bg-indigo-500/20 text-indigo-300 border border-indigo-400/40 rounded-lg text-xs font-bold">
            LEGER DATA MURID PEMBAYARAN SPP
            {{ $ruanganTerpilih ? '(' . strtoupper($ruanganTerpilih->nama_ruangan) . ')' : '(' . $legerPerRuangan->count() . ' RUANGAN)' }}
        </div>
        <button onclick="window.print()"
            class="px-5 py-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded-lg text-xs font-black flex items-center gap-1.5 transition-all shadow-md active:scale-95 cursor-pointer">
            Cetak / Simpan PDF
        </button>
        <button onclick="window.close()"
            class="px-4 py-2 bg-slate-700 hover:bg-slate-600 text-white rounded-lg text-xs font-bold transition-all shadow-md cursor-pointer">
            Tutup
        </button>
    </div>

    @php
        $singkatBulan = function (?string $nama): string {
            $map = [
                'Syawal' => 'Syw',
                'Dzul Qadah' => 'Dz.Q',
                "Dzul Qa'dah" => 'Dz.Q',
                'Dzul Hijjah' => 'Dz.H',
                'Muharram' => 'Muh',
                'Shafar' => 'Shf',
                'Rabiul Awal' => 'R.Aw',
                'Rabiul Tsani' => 'R.Ts',
                'Jumadal Ula' => 'J.Ul',
                'Jumadal Akhir' => 'J.Ak',
                'Rajab' => 'Raj',
                'Syaban' => 'Syb',
                "Sya'ban" => 'Syb',
            ];
            return $map[$nama] ?? \Illuminate\Support\Str::limit((string) $nama, 4, '');
        };
    @endphp

    @forelse ($legerPerRuangan as $item)
        <div class="sheet">
            <div class="kop-surat">
                <div style="width: 48%;">
                    <img src="{{ asset(getSetting('kop_logo')) }}" alt="Kop Surat" class="kop-logo" />
                </div>
                <div class="kop-right">
                    <h1>LEGER DATA MURID PEMBAYARAN SPP / SYAHRIYAH</h1>
                    <p>
                        Ruangan: <strong>{{ $item->ruangan->nama_ruangan }}</strong>
                        ({{ $item->ruangan->level->nama_level ?? '-' }})
                        &bull; Wali Ruangan: <strong>{{ $item->ruangan->waliRuangan->nama_lengkap ?? '-' }}</strong>
                    </p>
                    <p>
                        Tahun Pelajaran:
                        <strong>{{ $tahunPelajaran->nama_hijriyah ?? '-' }} H | {{ $tahunPelajaran->nama_masehi ?? '-' }} M</strong>
                        @if ($bulanTerpilih)
                            &bull; Sorotan Bulan: <strong>{{ $bulanTerpilih->nama_bulan }}</strong>
                        @endif
                    </p>
                </div>
            </div>
            <div class="garis-ganda"></div>

            <!-- KPI RINGKAS RUANGAN -->
            <div class="kpi-strip">
                <div class="kpi-box">
                    <div class="label">Total Murid Aktif</div>
                    <div class="value">{{ $item->rows->count() }} Murid</div>
                </div>
                <div class="kpi-box">
                    <div class="label">Lunas Semua Bulan Terbit</div>
                    <div class="value" style="color: #059669;">{{ $item->murid_lunas_semua_count }} Murid</div>
                </div>
                <div class="kpi-box">
                    <div class="label">Total Terbayar</div>
                    <div class="value" style="color: #059669;">Rp {{ number_format($item->total_terbayar_nominal, 0, ',', '.') }}</div>
                </div>
                <div class="kpi-box">
                    <div class="label">Sisa Tunggakan</div>
                    <div class="value" style="color: #e11d48;">Rp {{ number_format($item->total_tunggakan_nominal, 0, ',', '.') }}</div>
                </div>
            </div>

            <!-- TABEL LEGER PER MURID -->
            <table class="data-table">
                <thead>
                    <tr>
                        <th style="width: 24px;">No</th>
                        <th style="width: 68px;">NISM</th>
                        <th style="text-align: left; min-width: 145px;">Nama Murid</th>
                        <th style="width: 24px;">L/P</th>
                        @foreach ($daftarBulan as $bln)
                            @php $isColActive = (string) $selectedBulanId === (string) $bln->id; @endphp
                            <th class="{{ $isColActive ? 'col-active' : '' }}" title="{{ $bln->nama_bulan }}">
                                {{ $singkatBulan($bln->nama_bulan) }}
                            </th>
                        @endforeach
                        <th style="width: 38px;">Lns</th>
                        <th style="width: 72px; text-align: right;">Terbayar (Rp)</th>
                        <th style="width: 72px; text-align: right;">Tunggakan (Rp)</th>
                    </tr>
                </thead>
                <tbody>
                    @foreach ($item->rows as $row)
                        <tr>
                            <td style="text-align: center; color: #64748b;">{{ $loop->iteration }}</td>
                            <td style="text-align: center; font-family: monospace; font-size: 8.5px;">{{ $row->murid->nism ?? '-' }}</td>
                            <td style="font-weight: 700; color: #0f172a;">{{ $row->murid->nama_lengkap }}</td>
                            <td style="text-align: center; color: #475569;">{{ $row->murid->jenis_kelamin ?? '-' }}</td>
                            @foreach ($daftarBulan as $bln)
                                @php $cell = $row->sel_bulan[$bln->id] ?? null; @endphp
                                <td style="text-align: center;">
                                    @if (!$cell || $cell->status === 'belum_terbit')
                                        <span class="badge-kosong">&mdash;</span>
                                    @elseif ($cell->status === 'lunas')
                                        <span class="badge-lunas">&#10003;</span>
                                    @elseif ($cell->status === 'donatur')
                                        <span class="badge-donatur">DNT</span>
                                    @else
                                        <span class="badge-belum">&#10007;</span>
                                    @endif
                                </td>
                            @endforeach
                            <td style="text-align: center; font-weight: 700; color: #334155;">
                                {{ $row->terpenuhi_count }}/{{ $row->issued_count }}
                            </td>
                            <td style="text-align: right; font-weight: 700; color: #059669;">
                                {{ number_format($row->terbayar_nominal, 0, ',', '.') }}
                            </td>
                            <td style="text-align: right; font-weight: 700; color: {{ $row->tunggakan_nominal > 0 ? '#e11d48' : '#64748b' }};">
                                {{ number_format($row->tunggakan_nominal, 0, ',', '.') }}
                            </td>
                        </tr>
                    @endforeach
                </tbody>
                <tfoot>
                    <tr>
                        <td colspan="4" style="text-align: right; text-transform: uppercase;">Total / Lunas Per Bulan</td>
                        @foreach ($daftarBulan as $bln)
                            @php $bs = $item->bulan_stats[$bln->id] ?? ['lunas_dan_donatur' => 0, 'total' => 0]; @endphp
                            <td style="text-align: center; font-size: 8px;">
                                {{ $bs['lunas_dan_donatur'] }}/{{ $bs['total'] }}
                            </td>
                        @endforeach
                        <td style="text-align: center; font-size: 8px;">
                            {{ $item->total_tagihan_terpenuhi }}/{{ $item->total_tagihan_count }}
                        </td>
                        <td style="text-align: right; color: #059669;">
                            {{ number_format($item->total_terbayar_nominal, 0, ',', '.') }}
                        </td>
                        <td style="text-align: right; color: #e11d48;">
                            {{ number_format($item->total_tunggakan_nominal, 0, ',', '.') }}
                        </td>
                    </tr>
                </tfoot>
            </table>

            <div class="legend-bar">
                <strong>Keterangan:</strong>
                <span><span class="badge-lunas">&#10003;</span> Lunas</span>
                <span><span class="badge-donatur">DNT</span> Ditanggung Donatur / Bebas</span>
                <span><span class="badge-belum">&#10007;</span> Belum Lunas</span>
                <span><span class="badge-kosong">&mdash;</span> Tagihan Belum Terbit</span>
                @if ($item->total_donatur_nominal > 0)
                    <span>&bull; Total Ditanggung Donatur: <strong>Rp {{ number_format($item->total_donatur_nominal, 0, ',', '.') }}</strong></span>
                @endif
            </div>

            <!-- TANDA TANGAN -->
            <table class="signature-table">
                <tr>
                    <td style="width: 50%;">
                        <p style="margin: 0; font-size: 9.5px;">Mengetahui,</p>
                        <p style="margin: 2px 0 4px 0; font-size: 9.5px; font-weight: bold;">Pengasuh Madrasah</p>
                        <div style="min-height: 54px; display: flex; justify-content: center; align-items: center;">
                            @if (!empty($pengasuh?->id))
                                {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(52)->generate(
                                    URL::signedRoute('profil.publik', ['tipe' => 'pengurus', 'id' => $pengasuh->id]),
                                ) !!}
                            @else
                                <div style="height: 44px;"></div>
                            @endif
                        </div>
                        <p style="margin: 4px 0 0 0; font-size: 9.5px; font-weight: bold; text-decoration: underline; text-transform: uppercase;">
                            {{ $pengasuh?->anggota?->nama_lengkap ?? ($pengasuh?->nama ?? 'Pengasuh Madrasah') }}
                        </p>
                    </td>
                    <td style="width: 50%;">
                        <p style="margin: 0; font-size: 9.5px;">Somor Koneng, {{ \Carbon\Carbon::now()->translatedFormat('d F Y') }}</p>
                        <p style="margin: 2px 0 4px 0; font-size: 9.5px; font-weight: bold;">Bendahara Madrasah</p>
                        <div style="min-height: 54px; display: flex; justify-content: center; align-items: center;">
                            @if (!empty($bendahara?->id))
                                {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(52)->generate(
                                    URL::signedRoute('profil.publik', ['tipe' => 'pengurus', 'id' => $bendahara->id]),
                                ) !!}
                            @else
                                <div style="height: 44px;"></div>
                            @endif
                        </div>
                        <p style="margin: 4px 0 0 0; font-size: 9.5px; font-weight: bold; text-decoration: underline; text-transform: uppercase;">
                            {{ $bendahara?->anggota?->nama_lengkap ?? ($bendahara?->nama ?? (auth()->user()->name ?? 'Bendahara')) }}
                        </p>
                    </td>
                </tr>
            </table>
        </div>
    @empty
        <div class="sheet" style="display: flex; align-items: center; justify-content: center; text-align: center;">
            <div>
                <h2 style="font-size: 16px; font-weight: 800; color: #334155; margin-bottom: 6px;">
                    Data Leger Pembayaran SPP Tidak Ditemukan
                </h2>
                <p style="font-size: 11px; color: #64748b;">
                    Belum ada data murid aktif atau tagihan SPP pada filter tahun pelajaran dan ruangan yang dipilih.
                </p>
            </div>
        </div>
    @endforelse
</body>

</html>
