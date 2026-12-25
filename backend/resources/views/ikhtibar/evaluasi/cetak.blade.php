<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rekap Catatan Evaluasi Ikhtibar {{ $kegiatan->ikhtibar_ke }}</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        @page {
            size: A4 portrait;
            margin: 12mm 14mm;
        }

        @media print {
            .no-print {
                display: none !important;
            }

            body {
                background: #fff !important;
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }
        }

        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            font-size: 11px;
            color: #1e293b;
        }

        table.rekap {
            width: 100%;
            border-collapse: collapse;
        }

        table.rekap th,
        table.rekap td {
            border: 1px solid #334155;
            padding: 6px 8px;
            vertical-align: top;
        }

        table.rekap th {
            background: #f1f5f9;
            font-weight: 700;
            text-align: left;
        }
    </style>
</head>

<body class="bg-slate-100 p-4 print:p-0">
    <div class="no-print max-w-[210mm] mx-auto mb-4 flex items-center justify-between bg-slate-900 text-white px-4 py-3 rounded-xl">
        <div class="text-xs font-bold">
            Rekap Catatan Evaluasi {{ $kegiatan->nama_kegiatan }} ({{ $kegiatan->ikhtibar_ke }})
        </div>
        <button onclick="window.print()"
            class="px-4 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-bold cursor-pointer">
            <i class="bi bi-printer-fill me-1"></i> Cetak / Simpan PDF
        </button>
    </div>

    <div class="max-w-[210mm] mx-auto bg-white p-6 print:p-0 shadow-md print:shadow-none">
        <!-- Kop -->
        <div class="flex items-center justify-between border-b-2 border-slate-800 pb-3 mb-4">
            <div class="flex items-center gap-3">
                @if ($kegiatan->kop_logo_ikhtibar)
                    <img src="{{ asset('storage/' . $kegiatan->kop_logo_ikhtibar) }}" alt="Kop Ikhtibar"
                        class="h-14 w-auto object-contain">
                @else
                    <img src="{{ asset(getSetting('kop_logo', getSetting('app_logo', 'assets/LOGO MDT.png'))) }}"
                        alt="Logo" class="h-14 w-auto object-contain">
                @endif
            </div>
            <div class="text-right">
                <h1 class="text-sm font-black uppercase text-slate-900">
                    REKAPITULASI CATATAN EVALUASI IKHTIBAR
                </h1>
                <p class="text-xs font-bold text-slate-700">
                    {{ $kegiatan->nama_kegiatan }} {{ $kegiatan->ikhtibar_ke }}
                </p>
                <p class="text-[10px] text-slate-500">
                    Tahun Pelajaran {{ $tahunPelajaran?->nama_hijriyah }} H / {{ $tahunPelajaran?->nama_masehi }} M
                </p>
            </div>
        </div>

        @php
            $sections = [
                'pra_acara'   => 'A. EVALUASI PRA ACARA',
                'saat_acara'  => 'B. EVALUASI SAAT ACARA',
                'pasca_acara' => 'C. EVALUASI PASCA ACARA',
            ];
            if ($selectedTahap && isset($sections[$selectedTahap])) {
                $sections = [$selectedTahap => $sections[$selectedTahap]];
            }
        @endphp

        @foreach ($sections as $key => $title)
            @php $rows = $grouped[$key] ?? collect(); @endphp
            <div class="mb-5">
                <h2 class="text-xs font-black uppercase tracking-wide text-slate-900 mb-2">
                    {{ $title }} ({{ $rows->count() }} Catatan)
                </h2>
                <table class="rekap text-[10.5px]">
                    <thead>
                        <tr>
                            <th style="width: 28px; text-align: center;">No</th>
                            <th style="width: 145px;">Pengisi / Divisi</th>
                            <th>Judul &amp; Catatan Evaluasi</th>
                            <th style="width: 190px;">Saran / Rekomendasi Perbaikan</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse ($rows as $idx => $r)
                            <tr>
                                <td style="text-align: center; font-weight: 700;">{{ $idx + 1 }}</td>
                                <td>
                                    <div class="font-bold text-slate-900">
                                        {{ $r->divisi ? $r->divisi->nama_divisi : $r->kelompok_pengisi }}
                                    </div>
                                    <div class="text-[9.5px] text-slate-600">{{ $r->jabatan_pengisi ?? '-' }}</div>
                                    <div class="text-[9.5px] text-slate-500 mt-0.5">{{ $r->nama_penginput }}</div>
                                    <div class="text-[9px] text-slate-400">
                                        {{ $r->tanggal_evaluasi ? $r->tanggal_evaluasi->translatedFormat('d M Y') : '-' }}
                                    </div>
                                </td>
                                <td>
                                    <div class="font-bold text-slate-900 mb-0.5">{{ $r->judul }}</div>
                                    <div class="whitespace-pre-line text-slate-700">{{ $r->catatan_evaluasi }}</div>
                                </td>
                                <td class="whitespace-pre-line text-slate-700">
                                    {{ $r->saran_perbaikan ?: '-' }}
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="4" style="text-align: center; color: #64748b; font-style: italic;">
                                    Tidak ada catatan evaluasi pada tahap ini.
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        @endforeach

        <!-- Tanda Tangan Panitia -->
        <div class="grid grid-cols-2 gap-8 mt-8 text-center text-[10.5px]" style="page-break-inside: avoid;">
            <div>
                <p>Mengetahui,</p>
                <p class="font-bold">Ketua Panitia Ikhtibar</p>
                <div class="h-14"></div>
                <p class="font-bold underline">
                    {{ $ketua?->ustadz?->nama_lengkap ?? $ketua?->nama_lengkap ?? '.................................' }}
                </p>
            </div>
            <div>
                <p>Bangkalan, {{ now()->translatedFormat('d F Y') }}</p>
                <p class="font-bold">Sekretaris Panitia Ikhtibar</p>
                <div class="h-14"></div>
                <p class="font-bold underline">
                    {{ $sekretaris?->ustadz?->nama_lengkap ?? $sekretaris?->nama_lengkap ?? '.................................' }}
                </p>
            </div>
        </div>
    </div>
</body>

</html>
