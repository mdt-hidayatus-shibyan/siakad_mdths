<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Models\Koperasi\MutasiStokKoperasi;
use App\Services\Koperasi\KoperasiService;
use Illuminate\Http\Request;

class KoperasiStokApiController extends Controller
{
    public function __construct(protected KoperasiService $koperasiService) {}

    public function getMutasi(Request $request)
    {
        $query = MutasiStokKoperasi::with(['produk.kategori', 'petugas']);

        if ($request->filled('produk_id')) {
            $query->where('produk_id', $request->produk_id);
        }

        if ($request->filled('jenis_mutasi')) {
            $query->where('jenis_mutasi', $request->jenis_mutasi);
        }

        if ($request->filled('tanggal_mulai') && $request->filled('tanggal_akhir')) {
            $query->whereBetween('created_at', [
                $request->tanggal_mulai . ' 00:00:00',
                $request->tanggal_akhir . ' 23:59:59',
            ]);
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->search);
            $query->where(function ($q) use ($search) {
                $q->where('referensi', 'like', "%{$search}%")
                    ->orWhere('keterangan', 'like', "%{$search}%")
                    ->orWhereHas('produk', function ($pq) use ($search) {
                        $pq->where('nama_produk', 'like', "%{$search}%")
                            ->orWhere('kode_produk', 'like', "%{$search}%");
                    });
            });
        }

        $perPage = min(50, max(10, (int) $request->input('per_page', 25)));
        $paginated = $query->orderBy('id', 'desc')->paginate($perPage);

        $items = collect($paginated->items())->map(fn(MutasiStokKoperasi $m) => [
            'id' => $m->id,
            'produk_id' => $m->produk_id,
            'kode_produk' => $m->produk?->kode_produk ?? '-',
            'nama_produk' => $m->produk?->nama_produk ?? '-',
            'satuan' => $m->produk?->satuan ?? 'pcs',
            'jenis_mutasi' => $m->jenis_mutasi,
            'jumlah' => (int) $m->jumlah,
            'stok_sebelum' => (int) $m->stok_sebelum,
            'stok_sesudah' => (int) $m->stok_sesudah,
            'referensi' => $m->referensi,
            'keterangan' => $m->keterangan,
            'petugas_nama' => $m->petugas?->name ?? '-',
            'created_at' => $m->created_at?->format('Y-m-d H:i:s'),
        ]);

        return response()->json([
            'success' => true,
            'data' => [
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

    public function restock(Request $request)
    {
        $validated = $request->validate([
            'produk_id' => 'required|exists:produk_koperasis,id',
            'jumlah' => 'required|integer|min:1',
            'harga_beli' => 'nullable|numeric|min:0',
            'referensi' => 'nullable|string|max:100',
            'keterangan' => 'required|string|max:500',
        ]);

        try {
            $mutasi = $this->koperasiService->tambahStokMasuk(
                (int) $validated['produk_id'],
                (int) $validated['jumlah'],
                isset($validated['harga_beli']) ? (float) $validated['harga_beli'] : null,
                $validated['referensi'] ?? null,
                $validated['keterangan'],
                $request->user()->id
            );

            return response()->json([
                'success' => true,
                'message' => "Stok masuk +{$validated['jumlah']} {$mutasi->produk->satuan} berhasil dicatat.",
                'data' => $mutasi,
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    public function opname(Request $request)
    {
        $validated = $request->validate([
            'produk_id' => 'required|exists:produk_koperasis,id',
            'stok_fisik' => 'required|integer|min:0',
            'keterangan' => 'required|string|max:500',
        ]);

        try {
            $mutasi = $this->koperasiService->penyesuaianStockOpname(
                (int) $validated['produk_id'],
                (int) $validated['stok_fisik'],
                $validated['keterangan'],
                $request->user()->id
            );

            return response()->json([
                'success' => true,
                'message' => "Stock opname '{$mutasi->produk->nama_produk}' menjadi {$validated['stok_fisik']} {$mutasi->produk->satuan} berhasil disimpan.",
                'data' => $mutasi,
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }
}
