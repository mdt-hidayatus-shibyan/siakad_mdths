<!DOCTYPE html>
<html lang="id">

<head>
    <link rel="icon" type="image/x-icon" href="{{ asset(getSetting('app_logo', 'assets/LOGO MDT.png')) }}" />
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Label_Alas_Ujian_IMNI_{{ $selectedTahun->nama_masehi ?? '' }}</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800;900&display=swap"
        rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>

    <style>
        @media print {
            @page {
                size: A4 portrait;
                margin: 0.7cm;
            }

            body {
                padding: 0 !important;
                margin: 0 !important;
                background: #ffffff !important;
                -webkit-print-color-adjust: exact;
                print-color-adjust: exact;
            }

            .no-print {
                display: none !important;
            }

            .sheet-page {
                box-shadow: none !important;
                margin: 0 !important;
                padding: 0 !important;
                max-width: 100% !important;
                border: none !important;
            }

            .label-alas {
                page-break-inside: avoid;
                break-inside: avoid;
            }
        }

        body {
            font-family: 'Plus Jakarta Sans', sans-serif;
            background: #e2e8f0;
            color: #0f172a;
            margin: 0;
            padding: 0;
        }

        .sheet-page {
            background: #ffffff;
            max-width: 21cm;
            min-height: 29.7cm;
            margin: 14px auto 32px auto;
            padding: 0.7cm;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .label-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 8px;
        }

        .label-grid.cols-3 {
            grid-template-columns: repeat(3, 1fr);
            gap: 6px;
        }

        .label-alas {
            border: 1.5px dashed #10B981;
            padding: 3px;
            background: #ffffff;
            break-inside: avoid;
            page-break-inside: avoid;
        }

        .label-inner {
            border: 2px solid #10B981;
            border-radius: 6px;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            height: 100%;
        }

        .label-header {
            background: #10B981;
            color: #ffffff;
            padding: 5px 9px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 6px;
        }

        .label-grid.cols-3 .label-header {
            padding: 4px 6px;
        }

        .label-body {
            padding: 8px 10px 9px 10px;
            display: flex;
            flex-direction: column;
            gap: 5px;
            flex: 1;
        }

        .label-grid.cols-3 .label-body {
            padding: 6px 7px 7px 7px;
            gap: 4px;
        }

        .field-row {
            display: flex;
            align-items: baseline;
            gap: 6px;
            line-height: 1.25;
        }

        .field-label {
            font-size: 9px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 0.04em;
            color: #64748b;
            width: 58px;
            flex-shrink: 0;
        }

        .label-grid.cols-3 .field-label {
            font-size: 7.5px;
            width: 44px;
        }

        .field-sep {
            font-size: 10px;
            font-weight: 700;
            color: #94a3b8;
            flex-shrink: 0;
        }

        .field-val-nism {
            font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
            font-size: 16px;
            font-weight: 900;
            color: #1e293b;
            letter-spacing: 0.04em;
        }

        .label-grid.cols-3 .field-val-nism {
            font-size: 10.5px;
        }

        .field-val-nama {
            font-size: 13px;
            font-weight: 900;
            color: #0f172a;
            text-transform: uppercase;
            line-height: 1.2;
            word-break: break-word;
        }

        .label-grid.cols-3 .field-val-nama {
            font-size: 10px;
        }

        .ruang-badge {
            background: #ffffff;
            color: #0f172a;
            padding: 2px 7px;
            border-radius: 4px;
            font-size: 10.5px;
            font-weight: 900;
            letter-spacing: 0.02em;
            white-space: nowrap;
        }

        .label-grid.cols-3 .ruang-badge {
            font-size: 8.5px;
            padding: 1.5px 5px;
        }
    </style>
</head>

<body>
    <!-- TOP ACTION BAR (NO PRINT) -->
    <div
        class="no-print sticky top-0 z-50 flex flex-wrap justify-between items-center py-3 px-4 sm:px-6 bg-slate-900 text-white gap-3 border-b border-slate-800 shadow-md">
        <div class="flex flex-wrap items-center gap-2.5">
            <a href="{{ route('peserta-imni.index', ['tahun_id' => $selectedTahun->id ?? null]) }}"
                class="px-3.5 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-200 text-xs font-bold transition-all inline-flex items-center gap-1.5">
                &larr; Kembali
            </a>
            <div
                class="px-3 py-1.5 bg-amber-500/20 text-amber-300 border border-amber-400/40 rounded-lg text-xs font-bold">
                LABEL ALAS UJIAN IMNI &bull; {{ $pesertas->count() }} Peserta
            </div>
        </div>

        <div class="flex flex-wrap items-center gap-2">
            <!-- Pilih Ukuran Kolom -->
            <div class="inline-flex rounded-lg bg-slate-800 p-0.5 border border-slate-700 text-xs font-bold">
                <button type="button" id="btnCols2" onclick="setGridCols(2)"
                    class="px-3 py-1 rounded-md bg-emerald-600 text-white cursor-pointer transition-all">
                    2 Kolom (Besar)
                </button>
                <button type="button" id="btnCols3" onclick="setGridCols(3)"
                    class="px-3 py-1 rounded-md text-slate-300 hover:text-white cursor-pointer transition-all">
                    3 Kolom (Sedang)
                </button>
            </div>

            <button type="button" onclick="window.print()"
                class="px-5 py-1.5 bg-emerald-600 hover:bg-emerald-700 text-white rounded-lg text-xs font-black flex items-center gap-1.5 transition-all shadow-md active:scale-95 cursor-pointer">
                <span>Cetak / Simpan PDF (Ctrl+P)</span>
            </button>
        </div>
    </div>

    <div class="sheet-page">
        @if ($pesertas->isNotEmpty())
            <div id="labelGrid" class="label-grid">
                @foreach ($pesertas as $p)
                    @php
                        $warnaTingkat = $p->tingkat?->kode_warna ?? ($p->level?->tingkat?->kode_warna ?? '#10B981');
                    @endphp
                    <div class="label-alas" style="border-color: {{ $warnaTingkat }};">
                        <div class="label-inner" style="border-color: {{ $warnaTingkat }};">
                            <!-- Header: Ruangan Asal -->
                            <div class="label-header" style="background: {{ $warnaTingkat }};">
                                <span
                                    style="font-size: 8.5px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.05em; color: #ffffff;">
                                    ALAS UJIAN IMNI
                                </span>
                                <span class="ruang-badge" style="color: {{ $warnaTingkat }};">
                                    {{ $p->ruanganAsal?->nama_ruangan ?? ($p->level?->nama_level ?? '-') }}
                                </span>
                            </div>

                            <!-- Body: Ruangan Asal, NISM, Nama Murid -->
                            <div class="label-body">

                                <div class="field-row">
                                    <span class="field-label">NISM</span>
                                    <span class="field-sep">:</span>
                                    <span class="field-val-nism">
                                        {{ $p->murid?->nism ?? '-' }}
                                    </span>
                                </div>
                                <div class="field-row" style="align-items: flex-start;">
                                    <span class="field-label" style="padding-top: 1px;">Nama</span>
                                    <span class="field-sep">:</span>
                                    <span class="field-val-nama">
                                        {{ $p->murid?->nama_lengkap ?? '-' }}
                                    </span>
                                </div>
                            </div>
                        </div>
                    </div>
                @endforeach
            </div>
        @else
            <div class="text-center py-16">
                <h3 class="text-sm font-black text-slate-800">Tidak ada data peserta untuk dicetak.</h3>
                <p class="text-xs text-slate-500 mt-1">
                    Silakan tarik data murid kelas akhir atau sesuaikan filter pada halaman Peserta IMNI.
                </p>
            </div>
        @endif
    </div>

    <script>
        function setGridCols(cols) {
            const grid = document.getElementById('labelGrid');
            const btn2 = document.getElementById('btnCols2');
            const btn3 = document.getElementById('btnCols3');
            if (!grid) return;

            if (cols === 3) {
                grid.classList.add('cols-3');
                btn3.className = 'px-3 py-1 rounded-md bg-emerald-600 text-white cursor-pointer transition-all';
                btn2.className = 'px-3 py-1 rounded-md text-slate-300 hover:text-white cursor-pointer transition-all';
            } else {
                grid.classList.remove('cols-3');
                btn2.className = 'px-3 py-1 rounded-md bg-emerald-600 text-white cursor-pointer transition-all';
                btn3.className = 'px-3 py-1 rounded-md text-slate-300 hover:text-white cursor-pointer transition-all';
            }
        }
    </script>
</body>

</html>
