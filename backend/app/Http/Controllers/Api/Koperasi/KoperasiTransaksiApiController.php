<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Models\Koperasi\PenjualanKoperasi;
use App\Services\Koperasi\KoperasiService;
use Illuminate\Http\Request;

class KoperasiTransaksiApiController extends Controller
{
    public function __construct(protected KoperasiService $koperasiService) {}

    public function index(Request $request)
    {
        $query = PenjualanKoperasi::with(['petugas', 'murid', 'ustadz', 'details']);

        if ($request->filled('tanggal_mulai') && $request->filled('tanggal_akhir')) {
            $query->whereBetween('tanggal', [
                $request->tanggal_mulai . ' 00:00:00',
                $request->tanggal_akhir . ' 23:59:59',
            ]);
        } elseif ($request->filled('tanggal')) {
            $query->whereDate('tanggal', $request->tanggal);
        }

        if ($request->filled('metode_pembayaran')) {
            $query->where('metode_pembayaran', $request->metode_pembayaran);
        }

        if ($request->filled('jenis_pelanggan')) {
            $query->where('jenis_pelanggan', $request->jenis_pelanggan);
        }

        if ($request->filled('status_pembayaran')) {
            $query->where('status_pembayaran', $request->status_pembayaran);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->search);
            $query->where(function ($q) use ($search) {
                $q->where('nomor_nota', 'like', "%{$search}%")
                    ->orWhere('nama_pelanggan_umum', 'like', "%{$search}%")
                    ->orWhereHas('murid', function ($mq) use ($search) {
                        $mq->where('nama_lengkap', 'like', "%{$search}%")
                            ->orWhere('nism', 'like', "%{$search}%");
                    })
                    ->orWhereHas('ustadz', function ($uq) use ($search) {
                        $uq->where('nama_lengkap', 'like', "%{$search}%")
                            ->orWhere('nigm', 'like', "%{$search}%");
                    });
            });
        }

        $totalOmzet = (float) (clone $query)->where('status', 'Selesai')->sum('total_akhir');
        $totalTrx = (clone $query)->count();
        $totalHutangAktif = (float) PenjualanKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->sum('total_akhir');
        $countHutangAktif = PenjualanKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->count();

        $perPage = min(50, max(10, (int) $request->input('per_page', 20)));
        $paginated = $query->orderBy('tanggal', 'desc')
            ->orderBy('id', 'desc')
            ->paginate($perPage);

        $items = collect($paginated->items())->map(fn(PenjualanKoperasi $p) => [
            'id' => $p->id,
            'nomor_nota' => $p->nomor_nota,
            'tanggal' => $p->tanggal?->format('Y-m-d H:i:s'),
            'petugas_nama' => $p->petugas?->name ?? '-',
            'jenis_pelanggan' => $p->jenis_pelanggan,
            'murid_id' => $p->murid_id,
            'ustadz_id' => $p->ustadz_id,
            'nama_pelanggan' => $p->nama_pelanggan,
            'total_item' => (int) $p->total_item,
            'subtotal' => (float) $p->subtotal,
            'diskon' => (float) $p->diskon,
            'total_akhir' => (float) $p->total_akhir,
            'laba_kotor' => (float) $p->laba_kotor,
            'metode_pembayaran' => $p->metode_pembayaran,
            'nominal_bayar' => (float) $p->nominal_bayar,
            'kembalian' => (float) $p->kembalian,
            'status' => $p->status,
            'status_pembayaran' => $p->status_pembayaran,
            'tanggal_pelunasan' => $p->tanggal_pelunasan?->format('Y-m-d H:i:s'),
            'metode_pelunasan' => $p->metode_pelunasan,
            'catatan' => $p->catatan,
        ]);

        return response()->json([
            'success' => true,
            'data' => [
                'ringkasan' => [
                    'total_omzet' => $totalOmzet,
                    'total_trx' => $totalTrx,
                    'total_hutang_aktif' => $totalHutangAktif,
                    'count_hutang_aktif' => $countHutangAktif,
                ],
                'items' => $items,
                'pagination' => [
                    'current_page' => $paginated->currentPage(),
                    'last_page' => $paginated->lastPage(),
                    'per_page' => $paginated->perPage(),
                    'total' => $paginated->total(),
                ],
            ],
        ]);
    }

    public function show(int $id)
    {
        $p = PenjualanKoperasi::with([
            'petugas',
            'petugasPelunasan',
            'murid.ruangans.level',
            'ustadz',
            'tabungan',
            'details.produk',
            'details.paket',
        ])->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => [
                'id' => $p->id,
                'nomor_nota' => $p->nomor_nota,
                'tanggal' => $p->tanggal?->format('Y-m-d H:i:s'),
                'petugas_id' => $p->petugas_id,
                'petugas_nama' => $p->petugas?->name ?? '-',
                'jenis_pelanggan' => $p->jenis_pelanggan,
                'murid_id' => $p->murid_id,
                'ustadz_id' => $p->ustadz_id,
                'nama_pelanggan' => $p->nama_pelanggan,
                'total_item' => (int) $p->total_item,
                'total_hpp' => (float) $p->total_hpp,
                'subtotal' => (float) $p->subtotal,
                'diskon' => (float) $p->diskon,
                'total_akhir' => (float) $p->total_akhir,
                'laba_kotor' => (float) $p->laba_kotor,
                'metode_pembayaran' => $p->metode_pembayaran,
                'nominal_bayar' => (float) $p->nominal_bayar,
                'kembalian' => (float) $p->kembalian,
                'status' => $p->status,
                'status_pembayaran' => $p->status_pembayaran,
                'tanggal_pelunasan' => $p->tanggal_pelunasan?->format('Y-m-d H:i:s'),
                'metode_pelunasan' => $p->metode_pelunasan,
                'petugas_pelunasan_nama' => $p->petugasPelunasan?->name,
                'saldo_tabungan_terakhir' => $p->tabungan ? (float) $p->tabungan->saldo : null,
                'nomor_rekening_tabungan' => $p->tabungan?->nomor_rekening,
                'catatan' => $p->catatan,
                'catatan_pelunasan' => $p->catatan_pelunasan,
                'cetak_web_url' => route('koperasi.kasir.struk', $p->id),
                'details' => $p->details->map(fn($d) => [
                    'id' => $d->id,
                    'tipe_item' => $d->tipe_item,
                    'produk_id' => $d->produk_id,
                    'paket_koperasi_id' => $d->paket_koperasi_id,
                    'kode_item' => $d->kode_item,
                    'nama_item' => $d->nama_item,
                    'satuan' => $d->satuan,
                    'harga_beli' => (float) $d->harga_beli,
                    'harga_jual' => (float) $d->harga_jual,
                    'jumlah' => (int) $d->jumlah,
                    'diskon_item' => (float) $d->diskon_item,
                    'subtotal' => (float) $d->subtotal,
                    'keuntungan' => (float) $d->keuntungan,
                    'rincian_paket' => $d->rincian_paket_json ?? [],
                ])->values()->all(),
            ],
        ]);
    }

    public function lunasiHutang(Request $request, int $id)
    {
        $validated = $request->validate([
            'metode_pelunasan' => 'required|in:Tunai,Potong_Tabungan,QRIS,Transfer',
            'nominal_bayar' => 'nullable|numeric|min:0',
            'catatan_pelunasan' => 'nullable|string|max:255',
        ]);

        try {
            $penjualan = $this->koperasiService->lunasiHutang($id, $validated, $request->user()->id);

            return response()->json([
                'success' => true,
                'message' => "Pelunasan hutang nota {$penjualan->nomor_nota} berhasil diproses.",
                'data' => [
                    'id' => $penjualan->id,
                    'nomor_nota' => $penjualan->nomor_nota,
                    'status_pembayaran' => $penjualan->status_pembayaran,
                    'total_akhir' => (float) $penjualan->total_akhir,
                    'nominal_bayar' => (float) $penjualan->nominal_bayar,
                    'kembalian' => (float) $penjualan->kembalian,
                    'metode_pelunasan' => $penjualan->metode_pelunasan,
                    'tanggal_pelunasan' => $penjualan->tanggal_pelunasan?->format('Y-m-d H:i:s'),
                ],
            ]);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }

    public function batal(Request $request, int $id)
    {
        $validated = $request->validate([
            'alasan' => 'required|string|max:255',
        ]);

        try {
            $penjualan = $this->koperasiService->batalTransaksi(
                $id,
                $validated['alasan'],
                $request->user()->id
            );

            return response()->json([
                'success' => true,
                'message' => "Transaksi nota {$penjualan->nomor_nota} berhasil dibatalkan dan stok telah dikembalikan.",
                'data' => [
                    'id' => $penjualan->id,
                    'nomor_nota' => $penjualan->nomor_nota,
                    'status' => $penjualan->status,
                ],
            ]);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }
}
