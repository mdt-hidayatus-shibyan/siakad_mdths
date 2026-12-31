<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Models\Koperasi\PenjualanDetailKoperasi;
use App\Models\Koperasi\PenjualanKoperasi;
use App\Models\Koperasi\ProdukKoperasi;
use App\Services\Koperasi\KoperasiService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class KoperasiDashboardApiController extends Controller
{
    public function __construct(protected KoperasiService $koperasiService) {}

    public function index(Request $request)
    {
        $raw = $this->koperasiService->getRingkasanDashboard();

        $totalHutangAktif = (float) PenjualanKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->sum('total_akhir');
        $countHutangAktif = PenjualanKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->count();

        $transaksiTerbaru = PenjualanKoperasi::with(['petugas', 'murid', 'ustadz'])
            ->orderBy('tanggal', 'desc')
            ->orderBy('id', 'desc')
            ->limit(8)
            ->get()
            ->map(fn(PenjualanKoperasi $p) => [
                'id' => $p->id,
                'nomor_nota' => $p->nomor_nota,
                'tanggal' => $p->tanggal?->format('Y-m-d H:i:s'),
                'jenis_pelanggan' => $p->jenis_pelanggan,
                'nama_pelanggan' => $p->nama_pelanggan,
                'total_item' => (int) $p->total_item,
                'total_akhir' => (float) $p->total_akhir,
                'metode_pembayaran' => $p->metode_pembayaran,
                'status' => $p->status,
                'status_pembayaran' => $p->status_pembayaran,
                'petugas_nama' => $p->petugas?->name ?? '-',
            ]);

        $thisMonth = date('Y-m');
        $topProduk = PenjualanDetailKoperasi::select(
            'kode_item',
            'nama_item',
            'tipe_item',
            'satuan',
            DB::raw('SUM(jumlah) as total_terjual'),
            DB::raw('SUM(subtotal) as total_nominal')
        )
            ->whereHas('penjualan', function ($q) use ($thisMonth) {
                $q->where('tanggal', 'like', "{$thisMonth}%")->where('status', 'Selesai');
            })
            ->groupBy('kode_item', 'nama_item', 'tipe_item', 'satuan')
            ->orderBy('total_terjual', 'desc')
            ->limit(5)
            ->get()
            ->map(fn($row) => [
                'kode_item' => $row->kode_item,
                'nama_item' => $row->nama_item,
                'tipe_item' => $row->tipe_item,
                'satuan' => $row->satuan,
                'total_terjual' => (int) $row->total_terjual,
                'total_nominal' => (float) $row->total_nominal,
            ]);

        $stokMenipis = ProdukKoperasi::with('kategori')
            ->where('status', 'Aktif')
            ->whereRaw('stok <= stok_minimum')
            ->orderBy('stok', 'asc')
            ->limit(10)
            ->get()
            ->map(fn(ProdukKoperasi $p) => [
                'id' => $p->id,
                'kode_produk' => $p->kode_produk,
                'nama_produk' => $p->nama_produk,
                'kategori' => $p->kategori?->nama_kategori ?? '-',
                'satuan' => $p->satuan,
                'stok' => (int) $p->stok,
                'stok_minimum' => (int) $p->stok_minimum,
                'harga_jual' => (float) $p->harga_jual,
                'foto_url' => $p->foto_url,
            ]);

        return response()->json([
            'success' => true,
            'data' => [
                'ringkasan' => [
                    'omzet_hari_ini' => (float) $raw['omzetHariIni'],
                    'laba_hari_ini' => (float) $raw['labaHariIni'],
                    'trx_hari_ini' => (int) $raw['trxHariIni'],
                    'omzet_bulan_ini' => (float) $raw['omzetBulanIni'],
                    'laba_bulan_ini' => (float) $raw['labaBulanIni'],
                    'trx_bulan_ini' => (int) $raw['trxBulanIni'],
                    'total_produk' => (int) $raw['totalProduk'],
                    'total_produk_aktif' => (int) $raw['totalProdukAktif'],
                    'total_paket' => (int) $raw['totalPaket'],
                    'stok_menipis_count' => (int) $raw['stokMenipisCount'],
                    'total_hutang_aktif' => $totalHutangAktif,
                    'count_hutang_aktif' => $countHutangAktif,
                ],
                'stok_menipis' => $stokMenipis,
                'top_produk' => $topProduk,
                'transaksi_terbaru' => $transaksiTerbaru,
            ],
        ]);
    }
}
