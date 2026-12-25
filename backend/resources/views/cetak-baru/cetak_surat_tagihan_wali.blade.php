<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
        rel="stylesheet">
    <title>Cetak Surat Sisa Tagihan Wali Murid (A4)</title>
    <style>
        @page {
            size: A4 portrait;
            margin: 7mm 11mm;
        }

        * {
            box-sizing: border-box;
        }

        html,
        body {
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Plus Jakarta Sans', Helvetica, Arial, sans-serif;
            color: #1e293b;
            background: #e2e8f0;
            font-size: 10.5px;
            line-height: 1.38;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
        }

        /* Toolbar Non-Print */
        .no-print {
            position: sticky;
            top: 0;
            z-index: 50;
            background: #0f172a;
            color: #f8fafc;
            padding: 10px 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            font-family: system-ui, -apple-system, sans-serif;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.25);
        }

        .no-print-title {
            display: flex;
            flex-direction: column;
            gap: 2px;
        }

        .no-print-title strong {
            font-size: 13px;
        }

        .no-print-title span {
            font-size: 11px;
            color: #94a3b8;
        }

        .no-print-actions {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .btn {
            border: none;
            border-radius: 8px;
            padding: 8px 14px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }

        .btn-print {
            background: #10b981;
            color: #ffffff;
        }

        .btn-print:hover {
            background: #059669;
        }

        .btn-close {
            background: #334155;
            color: #f8fafc;
        }

        .btn-close:hover {
            background: #475569;
        }

        /* Sheet A4 Portrait (Terkunci pas 1 lembar A4 per Wali Murid) */
        .page-sheet {
            width: 210mm;
            height: 297mm;
            margin: 14px auto;
            padding: 8mm 11mm;
            background: #ffffff;
            box-shadow: 0 8px 24px rgba(15, 23, 42, 0.14);
            position: relative;
            overflow: hidden;
            page-break-after: always;
            break-after: page;
        }

        .page-sheet:last-child {
            page-break-after: auto;
            break-after: auto;
        }

        .sheet-inner {
            width: 100%;
            height: 100%;
            display: flex;
            flex-direction: column;
            gap: 0;
        }

        /* Panel 1 (Sepertiga Atas A4: Kop + Tujuan Surat, berakhir tepat di batas lipatan ~99mm dari tepi atas) */
        .sheet-top-panel {
            min-height: 92mm;
            flex: 0 0 auto;
            display: flex;
            flex-direction: column;
            justify-content: flex-start;
            padding-bottom: 4mm;
        }

        /* Panel 2 & 3 (Isi Surat dari Salam s.d. Tanda Tangan di bawah garis lipatan pertama) */
        .sheet-fold-content {
            flex: 1 1 auto;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding-top: 3mm;
            min-height: 0;
        }

        .sheet-main {
            flex: 0 0 auto;
        }

        .sheet-bottom {
            flex: 0 0 auto;
            margin-top: auto;
            page-break-inside: avoid;
            break-inside: avoid;
        }

        /* Kop Surat (disamakan dengan Bukti Pelunasan SPP) */
        .kop-surat {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            border-bottom: 2px solid #e2e8f0;
            padding-bottom: 12px;
            margin-bottom: 16px;
            gap: 14px;
        }

        .kop-left {
            display: flex;
            align-items: center;
            gap: 12px;
            flex: 1;
            min-width: 0;
        }

        .kop-logo {
            max-width: 82%;
            height: auto;
            max-height: 90px;
            display: inline-block;
            object-fit: contain;
        }

        .kop-right {
            text-align: right;
            line-height: 1.4;
            flex-shrink: 0;
            white-space: nowrap;
        }

        .kop-right h1 {
            margin: 0;
            font-size: 13.5px;
            font-weight: 900;
            color: #334155;
            text-transform: uppercase;
        }

        .kop-right p {
            margin: 3px 0 0 0;
            font-size: 10px;
            color: #475569;
        }

        .kop-anak-list {
            margin-top: 5px;
            padding-top: 4px;
            border-top: 1px dashed #cbd5e1;
            max-width: 270px;
            margin-left: auto;
            white-space: normal;
            text-align: right;
            line-height: 1.35;
        }

        .kop-anak-item {
            font-size: 9px;
            color: #1e293b;
        }

        .kop-anak-ruangan {
            font-weight: 700;
            color: #0f766e;
        }

        /* Info Section (Penerima & Detail Surat) */
        .info-section {
            display: flex;
            justify-content: space-between;
            gap: 14px;
            margin-bottom: 0;
            font-size: 10.5px;
        }

        .info-box {
            width: 49%;
        }

        .info-title {
            font-weight: 900;
            color: #2563eb;
            font-size: 9.5px;
            margin-bottom: 5px;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }

        .info-table {
            width: 100%;
            border-collapse: collapse;
        }

        .info-table td {
            padding: 2.5px 0;
            color: #475569;
            vertical-align: top;
        }

        .info-table td:first-child {
            width: 90px;
        }

        .info-table .val {
            font-weight: 700;
            color: #0f172a;
        }

        .info-table.right-align td {
            text-align: right;
        }

        .info-table.right-align td:first-child {
            width: auto;
            padding-right: 8px;
        }

        .text-rose {
            color: #dc2626 !important;
            font-size: 11.5px;
        }

        /* Pembuka */
        .salam {
            font-style: italic;
            font-weight: 700;
            margin: 4px 0 3px 0;
            color: #0f172a;
            font-size: 10.5px;
        }

        .salam-pembuka {
            margin-top: 0;
            margin-bottom: 5px;
        }

        .paragraf {
            text-align: justify;
            margin: 0 0 8px 0;
            color: #334155;
            font-size: 10px;
            line-height: 1.42;
        }

        /* Info Putra/Putri (Ringkas horizontal agar hemat ruang vertikal) */
        .anak-box {
            border: 1px solid #cbd5e1;
            border-radius: 5px;
            padding: 4px 8px;
            margin-bottom: 7px;
            background: #f8fafc;
            font-size: 9.5px;
        }

        .anak-box-title {
            font-weight: 800;
            font-size: 8.5px;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            color: #1e293b;
            margin-bottom: 2px;
        }

        .anak-inline {
            display: flex;
            flex-wrap: wrap;
            gap: 3px 10px;
        }

        .anak-chip {
            display: inline-flex;
            align-items: center;
            gap: 3px;
        }

        /* Tabel Rincian Tagihan */
        .tagihan-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 6px;
            font-size: 9.3px;
        }

        .tagihan-table th,
        .tagihan-table td {
            border: 1px solid #cbd5e1;
            padding: 3.5px 5px;
            vertical-align: top;
        }

        .tagihan-table th {
            background: #0f172a;
            color: #ffffff;
            font-weight: 700;
            text-align: left;
            font-size: 8.3px;
            text-transform: uppercase;
            letter-spacing: 0.3px;
            border-color: #0f172a;
        }

        .tagihan-table td.num,
        .tagihan-table th.num {
            text-align: right;
            white-space: nowrap;
        }

        .tagihan-table td.center,
        .tagihan-table th.center {
            text-align: center;
        }

        .tagihan-table tbody tr:nth-child(even) {
            background: #f8fafc;
        }

        .badge-kat {
            display: inline-block;
            padding: 1px 5px;
            border-radius: 3px;
            font-size: 7.8pt;
            font-weight: 700;
            border: 1px solid #cbd5e1;
            background: #f1f5f9;
            color: #0f172a;
        }

        .total-row td {
            background: #fef2f2 !important;
            font-weight: 700;
            font-size: 10pt;
            color: #991b1b;
        }

        .terbilang-row td {
            background: #fffbeb !important;
            font-style: italic;
            font-size: 9pt;
            color: #78350f;
        }

        /* Ringkasan Per Kategori */
        .rekap-strip {
            display: flex;
            flex-wrap: wrap;
            gap: 5px;
            margin-bottom: 6px;
            font-size: 8.5px;
        }

        .rekap-pill {
            border: 1px solid #cbd5e1;
            background: #f8fafc;
            border-radius: 4px;
            padding: 2px 6px;
        }

        /* Box Catatan Pembayaran */
        .note-box {
            border-left: 3px solid #2563eb;
            background: #f8fafc;
            padding: 5px 8px;
            margin: 5px 0 6px 0;
            font-size: 9.3px;
            line-height: 1.38;
        }

        /* Tanda Tangan (disamakan dengan Bukti Pelunasan SPP) */
        .signature-area {
            text-align: center;
            font-size: 10.5px;
            margin-top: 6px;
            page-break-inside: avoid;
            break-inside: avoid;
        }

        .footer-signatures {
            display: flex;
            justify-content: space-between;
            margin-top: 8px;
        }

        .signature-box {
            width: 38%;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .signature-box svg {
            margin: 6px 0;
        }

        .sign-name {
            font-weight: 900;
            color: #0f172a;
            text-decoration: underline;
            text-transform: uppercase;
            font-size: 10px;
        }

        .sheet-footer {
            margin-top: 8px;
            padding-top: 4px;
            border-top: 1px dashed #cbd5e1;
            font-size: 8px;
            color: #64748b;
            display: flex;
            justify-content: space-between;
        }

        .lunas-box {
            border: 1.5px dashed #10b981;
            background: #ecfdf5;
            color: #065f46;
            border-radius: 6px;
            padding: 10px;
            text-align: center;
            font-weight: 700;
            margin: 8px 0;
        }

        @media print {
            body {
                background: #ffffff;
            }

            .no-print {
                display: none !important;
            }

            .page-sheet {
                width: 100%;
                height: 279mm;
                max-height: 279mm;
                min-height: 0;
                margin: 0;
                padding: 0;
                box-shadow: none;
            }
        }
    </style>
</head>

<body>
    <div class="no-print">
        <div class="no-print-title">
            <strong>Surat Pemberitahuan Sisa Tagihan Wali Murid (Ukuran Kertas A4 Portrait)</strong>
            <span>Total {{ $items->count() }} surat siap cetak &bull; Tahun Pelajaran
                {{ $tahunPelajaran?->nama_hijriyah }} ({{ $tahunPelajaran?->nama_masehi }})</span>
        </div>
        <div class="no-print-actions">
            <button type="button" class="btn btn-print" onclick="window.print()">
                Cetak Sekarang (A4)
            </button>
            <button type="button" class="btn btn-close" onclick="window.close()">
                Tutup
            </button>
        </div>
    </div>

    @php
        $namaLembaga = getSetting('nama_lembaga', 'MDT Hidayatus Shibyan');
        $kopLogo = getSetting('kop_logo');
        $tanggalFormatted = $tanggalSurat->locale('id')->translatedFormat('d F Y');
        $batasFormatted = $batasPembayaran ? $batasPembayaran->locale('id')->translatedFormat('d F Y') : null;
    @endphp

    @foreach ($items as $idx => $item)
        @php
            $wali = $item['wali'];
            $noUrutSurat = str_pad((string) ($idx + 1), 3, '0', STR_PAD_LEFT);
            $nomorLengkap = $nomorSuratPrefix . '/' . $noUrutSurat;
            $bd = $item['breakdown'];
        @endphp

        <div class="page-sheet">
            <div class="sheet-inner">
                <div class="sheet-top-panel">
                    {{-- KOP SURAT RESMI (disamakan dengan Bukti Lunas SPP) --}}
                    <div class="kop-surat">
                        <div class="kop-left">
                            @if ($kopLogo)
                                <img src="{{ asset($kopLogo) }}" alt="Kop Surat {{ $namaLembaga }}" class="kop-logo" />
                            @else
                                <div
                                    style="font-size: 15px; font-weight: 900; text-transform: uppercase; color: #0f172a;">
                                    {{ $namaLembaga }}
                                </div>
                            @endif
                        </div>
                        <div class="kop-right">
                            <h1>SURAT PEMBERITAHUAN SISA TAGIHAN</h1>
                            <p>No. Surat: <strong>{{ $nomorLengkap }}</strong></p>
                            <p>Tanggal Cetak: {{ $tanggalFormatted }}</p>
                            @if ($item['daftar_anak']->isNotEmpty())
                                <div class="kop-anak-list">
                                    @foreach ($item['daftar_anak'] as $anak)
                                        <div class="kop-anak-item">
                                            <strong>{{ strtoupper($anak['nama_lengkap']) }}</strong>
                                            <span class="kop-anak-ruangan">({{ $anak['ruangan'] }})</span>
                                        </div>
                                    @endforeach
                                </div>
                            @endif
                        </div>
                    </div>

                    {{-- INFORMASI PENERIMA & RINGKASAN SURAT --}}
                    <div class="info-section">
                        <div class="info-box">
                            <div class="info-title">KEPADA YTH. WALI MURID:</div>
                            <table class="info-table">
                                <tr>
                                    <td>Nama Wali</td>
                                    <td class="val">: {{ strtoupper($wali->nama_kepala_keluarga) }}</td>
                                </tr>
                                <tr>
                                    <td>No. Reg KK</td>
                                    <td class="val">: {{ $wali->no_registrasi ?? '-' }}</td>
                                </tr>
                                <tr>
                                    <td>Dusun / Alamat</td>
                                    <td class="val">: {{ $wali->kampung?->nama_kampung ?? '-' }}</td>
                                </tr>
                                @if ($wali->no_hp)
                                    <tr>
                                        <td>No. HP / WA</td>
                                        <td class="val">: {{ $wali->no_hp }}</td>
                                    </tr>
                                @endif
                            </table>
                        </div>

                        <div class="info-box">
                            <div class="info-title" style="text-align: right;">DETAIL PEMBERITAHUAN:</div>
                            <table class="info-table right-align">
                                <tr>
                                    <td>Perihal :</td>
                                    <td class="val">Pemberitahuan Sisa Tagihan</td>
                                </tr>
                                <tr>
                                    <td>Tahun Pelajaran :</td>
                                    <td class="val">{{ $tahunPelajaran?->nama_hijriyah }}
                                        ({{ $tahunPelajaran?->nama_masehi }})</td>
                                </tr>
                                @if ($batasFormatted)
                                    <tr>
                                        <td>Batas Pembayaran :</td>
                                        <td class="val">{{ $batasFormatted }}</td>
                                    </tr>
                                @endif
                                <tr>
                                    <td>Total Sisa :</td>
                                    <td class="val text-rose">Rp {{ number_format($item['total_sisa'], 0, ',', '.') }}
                                    </td>
                                </tr>
                            </table>
                        </div>
                    </div>
                </div>{{-- /.sheet-top-panel (Batas Lipatan 1/3 Atas A4) --}}

                <div class="sheet-fold-content">
                    <div class="sheet-main">
                        {{-- SALAM & PEMBUKA --}}
                        <div class="salam salam-pembuka">Assalamu'alaikum Warahmatullahi Wabarakatuh.</div>
                        <p class="paragraf">
                            Segala puji bagi Allah SWT semoga Bapak/Ibu beserta keluarga senantiasa dalam lindungan-Nya
                            dan
                            diberikan kelancaran rezeki.</p>
                        <p class="paragraf">
                            Dengan hormat, bersama surat ini kami sampaikan rincian sisa tanggungan administrasi
                            keuangan
                            pendidikan
                            di
                            <strong>{{ $namaLembaga }}</strong> untuk Tahun Pelajaran
                            <strong>{{ $tahunPelajaran?->nama_hijriyah }}
                                ({{ $tahunPelajaran?->nama_masehi }})</strong>
                            atas nama putra/putri Bapak/Ibu berikut:
                        </p>

                        {{-- DAFTAR PUTRA / PUTRI --}}
                        @if ($item['daftar_anak']->isNotEmpty())
                            <div class="anak-box">
                                <div class="anak-box-title">Putra / Putri Terdaftar:</div>
                                <div class="anak-inline">
                                    @foreach ($item['daftar_anak'] as $anakIdx => $anak)
                                        <span class="anak-chip">
                                            {{ $anakIdx + 1 }}. <strong>{{ $anak['nama_lengkap'] }}</strong>
                                            <span style="color: #475569;">({{ $anak['ruangan'] }})</span>
                                        </span>
                                    @endforeach
                                </div>
                            </div>
                        @endif

                        {{-- TABEL RINCIAN SISA TAGIHAN --}}
                        @if ($item['rows']->isNotEmpty())
                            <table class="tagihan-table">
                                <thead>
                                    <tr>
                                        <th class="center" style="width: 26px;">No</th>
                                        <th style="width: 88px;">Jenis</th>
                                        <th style="width: 120px;">Murid / Sasaran</th>
                                        <th>Uraian Tagihan &amp; Keterangan</th>
                                        <th class="num" style="width: 78px;">Tagihan</th>
                                        <th class="num" style="width: 76px;">Terbayar</th>
                                        <th class="num" style="width: 84px;">Sisa Tagihan</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    @foreach ($item['rows'] as $rowIdx => $row)
                                        <tr>
                                            <td class="center">{{ $rowIdx + 1 }}</td>
                                            <td>
                                                <span class="badge-kat">{{ $row['kategori_label'] }}</span>
                                            </td>
                                            <td>
                                                @if ($row['murid_id'])
                                                    <strong>{{ $row['nama_murid'] }}</strong>
                                                    <div style="font-size: 8pt; color: #475569;">{{ $row['ruangan'] }}
                                                    </div>
                                                @else
                                                    <strong>Wali Murid (KK)</strong>
                                                    <div style="font-size: 8pt; color: #475569;">{{ $row['periode'] }}
                                                    </div>
                                                @endif
                                            </td>
                                            <td>
                                                <strong>{{ $row['uraian'] }}</strong>
                                                @if ($row['murid_id'] && !empty($row['periode']))
                                                    <div style="font-size: 8pt; color: #475569;">{{ $row['periode'] }}
                                                    </div>
                                                @endif
                                            </td>
                                            <td class="num">Rp
                                                {{ number_format($row['nominal_awal'], 0, ',', '.') }}
                                            </td>
                                            <td class="num">Rp {{ number_format($row['sudah_bayar'], 0, ',', '.') }}
                                            </td>
                                            <td class="num"><strong>Rp
                                                    {{ number_format($row['sisa_tagihan'], 0, ',', '.') }}</strong>
                                            </td>
                                        </tr>
                                    @endforeach
                                    <tr class="total-row">
                                        <td colspan="4" style="text-align: right;">TOTAL SISA TAGIHAN KESELURUHAN
                                        </td>
                                        <td class="num">Rp {{ number_format($item['total_nominal'], 0, ',', '.') }}
                                        </td>
                                        <td class="num">Rp {{ number_format($item['total_terbayar'], 0, ',', '.') }}
                                        </td>
                                        <td class="num">Rp {{ number_format($item['total_sisa'], 0, ',', '.') }}
                                        </td>
                                    </tr>
                                    <tr class="terbilang-row">
                                        <td colspan="7">
                                            <strong>Terbilang:</strong> # {{ $item['terbilang'] }} #
                                        </td>
                                    </tr>
                                </tbody>
                            </table>

                            {{-- RINGKASAN PER KATEGORI --}}
                            <div class="rekap-strip">
                                @foreach ($kategoriLabels as $kKey => $kLabel)
                                    @if (($bd[$kKey] ?? 0) > 0)
                                        <div class="rekap-pill">
                                            <strong>{{ $kLabel }}:</strong> Rp
                                            {{ number_format($bd[$kKey], 0, ',', '.') }}
                                        </div>
                                    @endif
                                @endforeach
                            </div>
                        @else
                            <div class="lunas-box">
                                Alhamdulillah, seluruh rincian tagihan administrasi pada periode ini telah LUNAS (Sisa
                                Rp
                                0).
                            </div>
                        @endif

                        {{-- CATATAN & HARAPAN PENYELESAIAN --}}
                        <div class="note-box">
                            @if ($batasFormatted)
                                Dimohon kepada Bapak/Ibu untuk dapat menyelesaikan sisa tanggungan di atas paling lambat
                                pada
                                tanggal
                                <strong>{{ $batasFormatted }}</strong>.
                            @else
                                Dimohon kepada Bapak/Ibu untuk dapat menyelesaikan sisa tanggungan di atas melalui
                                Bagian
                                Administrasi / Bendahara {{ $namaLembaga }}.
                            @endif
                            @if ($catatanTambahan !== '')
                                <div style="margin-top: 3px;"><strong>Catatan:</strong> {{ $catatanTambahan }}</div>
                            @else
                                <div style="margin-top: 3px; font-size: 8.5pt; color: #334155;">
                                    Harap membawa surat ini atau menyebutkan Nomor Registrasi Wali Murid
                                    (<strong>{{ $wali->no_registrasi ?? '-' }}</strong>) saat melakukan
                                    pembayaran/konfirmasi.
                                    Apabila sudah melakukan pembayaran namun belum tercatat, mohon konfirmasi ke
                                    Bendahara
                                    dengan
                                    membawa bukti kuitansi.
                                </div>
                            @endif
                        </div>

                        <p class="paragraf" style="margin-bottom: 2px;">
                            Demikian surat pemberitahuan ini kami sampaikan. Atas perhatian, kerja sama, serta dukungan
                            Bapak/Ibu
                            kami ucapkan
                            <em>Jazakumullahu Khairan Katsiran</em>.
                        </p>
                        <div class="salam" style="margin-top: 2px;">Wassalamu'alaikum Warahmatullahi Wabarakatuh.</div>
                    </div>{{-- /.sheet-main --}}

                    <div class="sheet-bottom">
                        {{-- TANDA TANGAN QR (disamakan dengan Bukti Pelunasan SPP) --}}
                        <div class="signature-area">
                            Somor Koneng, {{ $tanggalFormatted }}<br>
                            <b>Mengetahui,</b>
                            <div class="footer-signatures">
                                <!-- Kolom Pengasuh -->
                                <div class="signature-box">
                                    <span>Pengasuh Madrasah</span>

                                    @if (!empty($pengasuh?->id))
                                        {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(58)->generate(
                                            URL::signedRoute('profil.publik', ['tipe' => 'pengurus', 'id' => $pengasuh->id]),
                                        ) !!}
                                    @else
                                        <div style="height: 58px; margin: 6px 0;"></div>
                                    @endif

                                    <span class="sign-name">
                                        {{ $pengasuh?->anggota?->nama_lengkap ?? ($pengasuh?->nama ?? 'Nama Pengasuh Belum Diatur') }}
                                    </span>
                                </div>

                                <!-- Kolom Sekretaris -->
                                <div class="signature-box">
                                    <span>Sekretaris</span>

                                    @if (!empty($sekretaris?->id))
                                        {!! \SimpleSoftwareIO\QrCode\Facades\QrCode::size(58)->generate(
                                            URL::signedRoute('profil.publik', ['tipe' => 'pengurus', 'id' => $sekretaris->id]),
                                        ) !!}
                                    @else
                                        <div style="height: 58px; margin: 6px 0;"></div>
                                    @endif

                                    <span class="sign-name">
                                        {{ $sekretaris?->anggota?->nama_lengkap ?? ($sekretaris?->nama ?? 'Nama Sekretaris Belum Diatur') }}
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="sheet-footer">
                            <span>Dokumen resmi sistem informasi {{ $namaLembaga }}</span>
                            <span>No. Reg: {{ $wali->no_registrasi ?? '-' }} &bull; Halaman Surat
                                {{ $idx + 1 }}/{{ $items->count() }}</span>
                        </div>
                    </div>{{-- /.sheet-bottom --}}
                </div>{{-- /.sheet-fold-content --}}
            </div>{{-- /.sheet-inner --}}
        </div>
    @endforeach

    <script>
        function fitSheetsToA4() {
            document.querySelectorAll('.page-sheet').forEach(function(sheet) {
                var topPanel = sheet.querySelector('.sheet-top-panel');
                var foldContent = sheet.querySelector('.sheet-fold-content');
                if (!foldContent) return;

                foldContent.style.zoom = '1';

                var style = window.getComputedStyle(sheet);
                var padTop = parseFloat(style.paddingTop) || 0;
                var padBottom = parseFloat(style.paddingBottom) || 0;
                var topH = topPanel ? topPanel.offsetHeight : 0;
                var availableBodyH = sheet.clientHeight - padTop - padBottom - topH;
                var neededBodyH = foldContent.scrollHeight;

                if (availableBodyH > 0 && neededBodyH > availableBodyH) {
                    var ratio = Math.max(0.58, (availableBodyH / neededBodyH) - 0.01);
                    foldContent.style.zoom = ratio.toFixed(4);
                }
            });
        }

        window.addEventListener('DOMContentLoaded', fitSheetsToA4);
        window.addEventListener('beforeprint', fitSheetsToA4);
        window.addEventListener('afterprint', fitSheetsToA4);
    </script>
</body>

</html>
