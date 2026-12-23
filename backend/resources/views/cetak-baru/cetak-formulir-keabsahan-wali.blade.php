<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Formulir Keabsahan Data Wali Murid &amp;
        Anak{{ $isSingle && $walis->isNotEmpty() ? ' - ' . $walis->first()->nama_kepala_keluarga : ($filterKampung ? ' - ' . $filterKampung->nama_kampung : '') }}
    </title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
        rel="stylesheet">
    <style>
        @page {
            size: A4 portrait;
            margin: 10mm 12mm;
        }

        * {
            box-sizing: border-box;
        }

        body {
            font-family: "Plus Jakarta Sans", Helvetica, Arial, sans-serif;
            margin: 0;
            padding: 0;
            background: #e2e8f0;
            color: #0f172a;
            font-size: 10.5px;
            line-height: 1.4;
            -webkit-print-color-adjust: exact;
            print-color-adjust: exact;
        }

        .no-print-bar {
            position: sticky;
            top: 0;
            z-index: 50;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            background: #0f172a;
            color: #f8fafc;
            padding: 10px 20px;
            border-bottom: 1px solid #334155;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
        }

        .toolbar-info {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 12px;
        }

        .toolbar-badge {
            background: rgba(16, 185, 129, 0.18);
            color: #6ee7b7;
            border: 1px solid rgba(16, 185, 129, 0.4);
            padding: 4px 10px;
            border-radius: 8px;
            font-weight: 800;
            font-size: 11px;
        }

        .toolbar-actions {
            display: flex;
            gap: 8px;
        }

        .btn-print {
            padding: 7px 16px;
            background: #059669;
            color: #fff;
            border: none;
            border-radius: 8px;
            font-weight: 800;
            font-size: 12px;
            cursor: pointer;
        }

        .btn-print:hover {
            background: #047857;
        }

        .btn-close {
            padding: 7px 14px;
            background: #334155;
            color: #e2e8f0;
            border: none;
            border-radius: 8px;
            font-weight: 700;
            font-size: 12px;
            cursor: pointer;
        }

        .pages-wrapper {
            padding: 16px 0 32px;
        }

        .formulir-page {
            width: 210mm;
            min-height: 277mm;
            margin: 0 auto 16px;
            background: #ffffff;
            padding: 10mm 12mm;
            box-shadow: 0 4px 18px rgba(15, 23, 42, 0.12);
            page-break-after: always;
            display: flex;
            flex-direction: column;
        }

        .formulir-page:last-child {
            page-break-after: auto;
        }

        .kop-surat {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 3px double #0f172a;
            padding-bottom: 8px;
            margin-bottom: 10px;
            gap: 12px;
        }

        .kop-logo {
            max-height: 82px;
            width: auto;
            max-width: 78%;
            object-fit: contain;
            display: block;
        }

        .kop-meta {
            text-align: right;
            flex-shrink: 0;
        }

        .reg-box {
            display: inline-block;
            border: 1.5px solid #0f172a;
            border-radius: 6px;
            padding: 4px 10px;
            text-align: center;
        }

        .reg-box-label {
            font-size: 8px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            color: #475569;
        }

        .reg-box-value {
            font-size: 12px;
            font-weight: 900;
            font-family: monospace;
            color: #0f172a;
        }

        .doc-title {
            text-align: center;
            margin: 6px 0 10px;
        }

        .doc-title h1 {
            margin: 0;
            font-size: 13px;
            font-weight: 900;
            letter-spacing: 0.4px;
            text-transform: uppercase;
            text-decoration: underline;
            text-underline-offset: 4px;
        }

        .doc-title p {
            margin: 4px 0 0;
            font-size: 10px;
            font-weight: 600;
            color: #334155;
        }

        .section-heading {
            background: #0f172a;
            color: #ffffff;
            padding: 5px 10px;
            font-size: 10px;
            font-weight: 800;
            letter-spacing: 0.5px;
            text-transform: uppercase;
            border-radius: 4px 4px 0 0;
            margin-top: 8px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .form-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 10px;
            font-size: 9.8px;
        }

        .form-table th {
            background: #f1f5f9;
            color: #1e293b;
            font-weight: 800;
            text-align: left;
            padding: 5px 8px;
            border: 1px solid #94a3b8;
            font-size: 9px;
            text-transform: uppercase;
        }

        .form-table td {
            padding: 4.5px 8px;
            border: 1px solid #94a3b8;
            vertical-align: top;
        }

        .col-label {
            width: 27%;
            font-weight: 700;
            color: #334155;
            background: #f8fafc;
        }

        .col-value {
            width: 39%;
            font-weight: 700;
            color: #0f172a;
        }

        .col-koreksi {
            width: 34%;
            color: #64748b;
            font-size: 9px;
        }

        .child-card {
            margin-bottom: 8px;
            page-break-inside: avoid;
        }

        .child-header {
            background: #e2e8f0;
            color: #0f172a;
            padding: 4px 8px;
            font-weight: 800;
            font-size: 9.8px;
            border: 1px solid #94a3b8;
            border-bottom: none;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .notice-box {
            margin-top: 8px;
            padding: 9px 12px;
            border: 1.5px solid #0f172a;
            background: #fefce8;
            border-radius: 6px;
            page-break-inside: avoid;
        }

        .notice-title {
            font-size: 10px;
            font-weight: 900;
            text-transform: uppercase;
            color: #92400e;
            margin: 0 0 4px;
            letter-spacing: 0.4px;
        }

        .notice-highlight {
            font-size: 11px;
            font-weight: 900;
            color: #0f172a;
            margin: 0 0 4px;
        }

        .notice-list {
            margin: 0;
            padding-left: 16px;
            font-size: 9.5px;
            color: #1e293b;
        }

        .notice-list li {
            margin-bottom: 2px;
        }

        .statement-text {
            margin: 10px 0 6px;
            font-size: 9.8px;
            text-align: justify;
            color: #1e293b;
        }

        .check-row {
            display: flex;
            gap: 18px;
            margin: 6px 0 8px;
            font-size: 9.8px;
            font-weight: 700;
        }

        .checkbox-box {
            display: inline-block;
            width: 11px;
            height: 11px;
            border: 1.4px solid #0f172a;
            vertical-align: -1.5px;
            margin-right: 5px;
            background: #fff;
        }

        .signature-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 12px;
            page-break-inside: avoid;
        }

        .signature-table td {
            width: 50%;
            text-align: center;
            vertical-align: top;
            padding: 4px 10px;
            font-size: 10px;
        }

        .ttd-space {
            height: 60px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 4px 0;
        }

        .ttd-name {
            font-weight: 800;
            text-decoration: underline;
            text-transform: uppercase;
        }

        .empty-state {
            width: 210mm;
            margin: 32px auto;
            background: #fff;
            padding: 40px 24px;
            text-align: center;
            border-radius: 10px;
            box-shadow: 0 4px 14px rgba(15, 23, 42, 0.1);
        }

        @media print {
            body {
                background: #ffffff;
            }

            .no-print {
                display: none !important;
            }

            .pages-wrapper {
                padding: 0;
            }

            .formulir-page {
                width: 100%;
                min-height: auto;
                margin: 0;
                padding: 0;
                box-shadow: none;
            }
        }
    </style>
</head>

<body>

    <!-- Action Bar (Hanya Tampil di Layar) -->
    <div class="no-print no-print-bar">
        <div class="toolbar-info">
            <span class="toolbar-badge">FORMULIR KEABSAHAN DATA WALI MURID &amp; ANAK</span>
            <span>
                Total: <strong>{{ $walis->count() }} Formulir KK</strong>
                @if ($filterKampung)
                    &bull; Kampung: <strong>({{ $filterKampung->kode }}) {{ $filterKampung->nama_kampung }}</strong>
                @endif
            </span>
        </div>
        <div class="toolbar-actions">
            <button onclick="window.print()" class="btn-print">Cetak / Simpan PDF</button>
            <button onclick="window.close()" class="btn-close">Tutup</button>
        </div>
    </div>

    @if ($walis->isEmpty())
        <div class="empty-state">
            <h2 style="margin: 0 0 8px;">Tidak Ada Data Wali Murid Aktif</h2>
            <p style="margin: 0; color: #64748b;">Tidak ditemukan data wali murid sesuai filter yang dipilih.</p>
        </div>
    @else
        @php
            $sekretaris = \App\Models\Kepengurusan\Pengurus::getAktifByJabatan('Sekretaris');
            $sekretarisQr = !empty($sekretaris?->id)
                ? \SimpleSoftwareIO\QrCode\Facades\QrCode::size(56)->margin(0)->generate(
                    \Illuminate\Support\Facades\URL::signedRoute('profil.publik', [
                        'tipe' => 'pengurus',
                        'id' => $sekretaris->id,
                    ]),
                )
                : null;
            $namaSekretaris =
                $sekretaris?->anggota?->nama_lengkap ??
                ($sekretaris?->nama ?? '( ................................................ )');
        @endphp
        <div class="pages-wrapper">
            @foreach ($walis as $wali)
                <div class="formulir-page">
                    <!-- KOP SURAT RESMI -->
                    <div class="kop-surat">
                        <img src="{{ asset(getSetting('kop_logo', getSetting('app_logo', 'assets/LOGO MDT.png'))) }}"
                            alt="Kop Surat Madrasah" class="kop-logo">
                        <div class="kop-meta">
                            <div class="reg-box">
                                <div class="reg-box-label">No. Registrasi KK</div>
                                <div class="reg-box-value">{{ $wali->no_registrasi ?: '-' }}</div>
                            </div>
                        </div>
                    </div>

                    <!-- JUDUL FORMULIR -->
                    <div class="doc-title">
                        <h1>Formulir Keabsahan Data Wali Murid dan Anak</h1>
                        <p>
                            Tahun Pelajaran:
                            <strong>{{ $tahunAktif->nama_hijriyah ?? '-' }} H / {{ $tahunAktif->nama_masehi ?? '-' }}
                                M</strong>
                            &bull; Zonasi Kampung:
                            <strong>{{ $wali->kampung ? "({$wali->kampung->kode}) {$wali->kampung->nama_kampung}" : '-' }}</strong>
                        </p>
                    </div>

                    <!-- A. DATA WALI MURID -->
                    <div class="section-heading">
                        <span>A. Data Wali Murid / Kartu Keluarga</span>
                        <span>Diisi koreksi jika data salah / kosong</span>
                    </div>
                    <table class="form-table">
                        <thead>
                            <tr>
                                <th class="col-label">Uraian Data</th>
                                <th class="col-value">Data Tercatat di Madrasah</th>
                                <th class="col-koreksi">Koreksi / Perbaikan (Jika Ada)</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td class="col-label">No. Kartu Keluarga (KK)</td>
                                <td class="col-value" style="font-family: monospace;">{{ $wali->no_kk ?: '-' }}</td>
                                <td class="col-koreksi"></td>
                            </tr>
                            <tr>
                                <td class="col-label">Nama Kepala Keluarga</td>
                                <td class="col-value">{{ $wali->nama_kepala_keluarga ?: '-' }}
                                    ({{ $wali->kepala_keluarga ?: 'Wali' }})</td>
                                <td class="col-koreksi"></td>
                            </tr>
                            <tr>
                                <td class="col-label">No. HP / WhatsApp Aktif</td>
                                <td class="col-value" style="font-family: monospace;">{{ $wali->no_hp ?: '-' }}</td>
                                <td class="col-koreksi"></td>
                            </tr>
                            <tr>
                                <td class="col-label">Email Aktif</td>
                                <td class="col-value" style="font-family: monospace;">{{ $wali->user?->email ?: '-' }}
                                </td>
                                <td class="col-koreksi"></td>
                            </tr>
                            <tr>
                                <td class="col-label">Kampung / Zonasi</td>
                                <td class="col-value">{{ $wali->kampung->nama_kampung ?? '-' }}</td>
                                <td class="col-koreksi"></td>
                            </tr>
                            <tr>
                                <td class="col-label">Alamat Lengkap</td>
                                <td class="col-value">{{ $wali->alamat_detail ?: '-' }}</td>
                                <td class="col-koreksi"></td>
                            </tr>
                        </tbody>
                    </table>

                    <!-- B. DATA ANAK / MURID -->
                    <div class="section-heading">
                        <span>B. Data Anak / Murid Terdaftar ({{ $wali->murids->count() }} Anak)</span>
                        <span>Periksa ejaan nama, NIK, TTL &amp; nama orang tua</span>
                    </div>

                    @if ($wali->murids->isEmpty())
                        <table class="form-table">
                            <tbody>
                                <tr>
                                    <td style="text-align: center; padding: 10px; color: #64748b;">
                                        Belum ada data murid yang tertaut pada Kartu Keluarga ini.
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    @else
                        @foreach ($wali->murids as $idx => $anak)
                            @php
                                $ruanganAktif = $anak->ruangans->first();
                                $namaRuangan =
                                    $ruanganAktif?->nama_ruangan ?? ($anak->ruanganMasuk?->nama_ruangan ?? '-');
                                $tglLahir = $anak->tanggal_lahir
                                    ? \Carbon\Carbon::parse($anak->tanggal_lahir)->translatedFormat('d F Y')
                                    : '-';
                                $ttl = trim(($anak->tempat_lahir ?: '-') . ', ' . $tglLahir);
                            @endphp
                            <div class="child-card">
                                <div class="child-header">
                                    <span>Anak Ke-{{ $idx + 1 }}: {{ $anak->nama_lengkap }} (NISM:
                                        {{ $anak->nism ?: '-' }})</span>
                                    <span>Ruangan: {{ $namaRuangan }} &bull; Status:
                                        {{ $anak->status ?? 'Aktif' }}</span>
                                </div>
                                <table class="form-table" style="margin-bottom: 0;">
                                    <tbody>
                                        <tr>
                                            <td class="col-label">Nama Lengkap / Panggilan</td>
                                            <td class="col-value">{{ $anak->nama_lengkap }} /
                                                {{ $anak->nama_panggilan ?: '-' }}</td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                        <tr>
                                            <td class="col-label">NIK Murid / NISN</td>
                                            <td class="col-value" style="font-family: monospace;">
                                                NIK: {{ $anak->nik ?: '-' }} &bull; NISN: {{ $anak->nisn ?: '-' }}
                                            </td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                        <tr>
                                            <td class="col-label">Jenis Kelamin / Anak Ke</td>
                                            <td class="col-value">
                                                {{ $anak->jenis_kelamin === 'L' ? 'Laki-laki' : ($anak->jenis_kelamin === 'P' ? 'Perempuan' : '-') }}
                                                &bull; Anak ke-{{ $anak->anak_ke ?: '-' }}
                                                ({{ $anak->hub_kel ?: 'Anak Kandung' }})
                                            </td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                        <tr>
                                            <td class="col-label">Tempat, Tanggal Lahir</td>
                                            <td class="col-value">{{ $ttl }}</td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                        <tr>
                                            <td class="col-label">Nama &amp; NIK Ayah</td>
                                            <td class="col-value">
                                                {{ $anak->nama_ayah ?: '-' }}
                                                @if ($anak->status_ayah)
                                                    ({{ $anak->status_ayah }})
                                                @endif
                                                <br>
                                                <span
                                                    style="font-weight: 500; font-family: monospace; font-size: 9px;">NIK:
                                                    {{ $anak->nik_ayah ?: '-' }}</span>
                                            </td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                        <tr>
                                            <td class="col-label">Nama &amp; NIK Ibu</td>
                                            <td class="col-value">
                                                {{ $anak->nama_ibu ?: '-' }}
                                                @if ($anak->status_ibu)
                                                    ({{ $anak->status_ibu }})
                                                @endif
                                                <br>
                                                <span
                                                    style="font-weight: 500; font-family: monospace; font-size: 9px;">NIK:
                                                    {{ $anak->nik_ibu ?: '-' }}</span>
                                            </td>
                                            <td class="col-koreksi"></td>
                                        </tr>
                                    </tbody>
                                </table>
                            </div>
                        @endforeach
                    @endif

                    <!-- C. KOTAK KETERANGAN LAMPIRAN KK -->
                    <div class="notice-box">
                        <div class="notice-title">Keterangan Penting (Mohon Diperhatikan)</div>
                        <p class="notice-highlight">
                            &#9733; Mohon lampirkan Fotocopy Kartu Keluarga (KK) terbaru saat mengembalikan formulir
                            ini.
                        </p>
                        <ol class="notice-list">
                            <li>Mohon periksa kembali seluruh data Wali Murid dan Anak di atas sesuai dengan Kartu
                                Keluarga (KK) dan Akta Kelahiran.</li>
                            <li>Jika terdapat kesalahan penulisan nama, NIK, tempat/tanggal lahir, nomor HP/WhatsApp,
                                alamat email, atau data masih kosong, mohon tuliskan perbaikannya dengan jelas pada
                                kolom <strong>Koreksi / Perbaikan</strong>.</li>
                            <li>Formulir yang telah diperiksa, ditandatangani, dan dilampiri <strong>Fotocopy Kartu
                                    Keluarga</strong> harap segera dikembalikan kepada Wali Ruangan / Pengurus Madrasah.
                            </li>
                        </ol>
                    </div>

                    <!-- D. PERNYATAAN & TANDA TANGAN -->
                    <div class="check-row">
                        <span><span class="checkbox-box"></span> Seluruh data di atas sudah BENAR &amp; SESUAI KK</span>
                        <span><span class="checkbox-box"></span> Ada perbaikan data (terlampir pada kolom
                            koreksi)</span>
                    </div>

                    <p class="statement-text">
                        Dengan ini saya selaku Orang Tua / Wali Murid menyatakan bahwa data Wali Murid dan Anak yang
                        tercantum di atas beserta perbaikan yang dituliskan adalah benar, sah, dan dapat
                        dipertanggungjawabkan untuk keperluan administrasi pendidikan, rapor, dan ijazah MDT Hidayatus
                        Shibyan.
                    </p>

                    <table class="signature-table">
                        <tr>
                            <td>
                                Mengetahui / Diterima Oleh,<br>
                                <strong>Sekretaris</strong>
                                <div class="ttd-space">
                                    @if ($sekretarisQr)
                                        {!! $sekretarisQr !!}
                                    @endif
                                </div>
                                <span class="ttd-name">{{ $namaSekretaris }}</span>
                            </td>
                            <td>
                                Somor Koneng, ........................ {{ date('Y') }}<br>
                                <strong>Orang Tua / Wali Murid</strong>
                                <div class="ttd-space"></div>
                                <span
                                    class="ttd-name">{{ $wali->nama_kepala_keluarga ?: '................................................' }}</span>
                            </td>
                        </tr>
                    </table>
                </div>
            @endforeach
        </div>
    @endif

</body>

</html>
