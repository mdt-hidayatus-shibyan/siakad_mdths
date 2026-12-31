<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Models\Koperasi\PenjualanDetailKoperasi;
use App\Models\Koperasi\PenjualanKoperasi;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class KoperasiLaporanApiController extends Controller
{
    public function index(Request $request)
    {
        $periodeType = $request->input('periode_type', 'bulan'); // hari | bulan | custom

        if ($periodeType === 'hari') {
            $tgl = $request->input('tanggal') ?: date('Y-m-d');
            $tglMulai = $tgl . ' 00:00:00';
            $tglAkhir = $tgl . ' 23:59:59';
            $judulPeriode = 'Hari ' . Carbon::parse($tgl)->translatedFormat('l, d F Y');
        } elseif ($periodeType === 'custom') {
            $tglMulai = ($request->input('tanggal_mulai') ?: date('Y-m-01')) . ' 00:00:00';
            $tglAkhir = ($request->input('tanggal_akhir') ?: date('Y-m-d')) . ' 23:59:59';
            $judulPeriode = Carbon::parse($tglMulai)->translatedFormat('d F Y') . ' s/d ' . Carbon::parse($tglAkhir)->translatedFormat('d F Y');
        } else {
            $bulan = $request->input('bulan') ?: date('Y-m');
            $tglMulai = $bulan . '-01 00:00:00';
            $tglAkhir = Carbon::parse($bulan . '-01')->endOfMonth()->format('Y-m-d 23:59:59');
            $judulPeriode = 'Bulan ' . Carbon::parse($bulan . '-01')->translatedFormat('F Y');
        }

        $query = PenjualanKoperasi::whereBetween('tanggal', [$tglMulai, $tglAkhir])
            ->where('status', 'Selesai');

        if ($request->filled('metode_pembayaran')) {
            $query->where('metode_pembayaran', $request->metode_pembayaran);
        }

        if ($request->filled('jenis_pelanggan')) {
            $query->where('jenis_pelanggan', $request->jenis_pelanggan);
        }

        $penjualans = $query->orderBy('tanggal', 'desc')->get();

        $totalTrx = $penjualans->count();
        $totalItemTerjual = (int) $penjualans->sum('total_item');
        $totalOmzet = (float) $penjualans->sum('total_akhir');
        $totalHpp = (float) $penjualans->sum('total_hpp');
        $totalDiskon = (float) $penjualans->sum('diskon');
        $totalLabaKotor = max(0, $totalOmzet - $totalHpp);

        $rekapMetode = [
            'Tunai' => (float) $penjualans->where('metode_pembayaran', 'Tunai')->sum('total_akhir'),
            'QRIS' => (float) $penjualans->where('metode_pembayaran', 'QRIS')->sum('total_akhir'),
            'Transfer' => (float) $penjualans->where('metode_pembayaran', 'Transfer')->sum('total_akhir'),
            'Potong_Tabungan' => (float) $penjualans->where('metode_pembayaran', 'Potong_Tabungan')->sum('total_akhir'),
            'Hutang' => (float) $penjualans->where('metode_pembayaran', 'Hutang')->sum('total_akhir'),
        ];

        $rekapPelanggan = [
            'Murid' => (float) $penjualans->where('jenis_pelanggan', 'Murid')->sum('total_akhir'),
            'Ustadz' => (float) $penjualans->where('jenis_pelanggan', 'Ustadz')->sum('total_akhir'),
            'Umum' => (float) $penjualans->where('jenis_pelanggan', 'Umum')->sum('total_akhir'),
        ];

        $penjualanIds = $penjualans->pluck('id')->all();
        $topItem = empty($penjualanIds)
            ? collect()
            : PenjualanDetailKoperasi::select(
                'kode_item',
                'nama_item',
                'tipe_item',
                'satuan',
                DB::raw('SUM(jumlah) as total_qty'),
                DB::raw('SUM(subtotal) as total_omzet'),
                DB::raw('SUM(keuntungan) as total_profit')
            )
                ->whereIn('penjualan_id', $penjualanIds)
                ->groupBy('kode_item', 'nama_item', 'tipe_item', 'satuan')
                ->orderBy('total_qty', 'desc')
                ->limit(10)
                ->get()
                ->map(fn($row) => [
                    'kode_item' => $row->kode_item,
                    'nama_item' => $row->nama_item,
                    'tipe_item' => $row->tipe_item,
                    'satuan' => $row->satuan,
                    'total_qty' => (int) $row->total_qty,
                    'total_omzet' => (float) $row->total_omzet,
                    'total_profit' => (float) $row->total_profit,
                ]);

        return response()->json([
            'success' => true,
            'data' => [
                'periode_type' => $periodeType,
                'judul_periode' => $judulPeriode,
                'tanggal_mulai' => substr($tglMulai, 0, 10),
                'tanggal_akhir' => substr($tglAkhir, 0, 10),
                'ringkasan' => [
                    'total_trx' => $totalTrx,
                    'total_item_terjual' => $totalItemTerjual,
                    'total_omzet' => $totalOmzet,
                    'total_hpp' => $totalHpp,
                    'total_diskon' => $totalDiskon,
                    'total_laba_kotor' => $totalLabaKotor,
                ],
                'rekap_metode' => $rekapMetode,
                'rekap_pelanggan' => $rekapPelanggan,
                'top_item' => $topItem,
            ],
        ]);
    }
}
