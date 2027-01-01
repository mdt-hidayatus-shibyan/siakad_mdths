<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Http\Requests\Koperasi\PembelianKoperasiRequest;
use App\Models\Koperasi\PembelianKoperasi;
use App\Services\Koperasi\KoperasiService;
use Illuminate\Http\Request;

class KoperasiPembelianApiController extends Controller
{
    public function __construct(protected KoperasiService $koperasiService) {}

    public function index(Request $request)
    {
        $query = PembelianKoperasi::with(['petugas', 'petugasPelunasan', 'details.produk']);

        if ($request->filled('status_pembayaran')) {
            $query->where('status_pembayaran', $request->status_pembayaran);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->search);
            $query->where(function ($q) use ($search) {
                $q->where('nomor_faktur', 'like', "%{$search}%")
                    ->orWhere('nomor_faktur_supplier', 'like', "%{$search}%")
                    ->orWhere('supplier', 'like', "%{$search}%");
            });
        }

        $thisMonth = date('Y-m');
        $totalBelanjaBulanIni = (float) PembelianKoperasi::where('tanggal', 'like', "{$thisMonth}%")
            ->where('status', 'Selesai')
            ->sum('total_nominal');
        $totalHutangSupplier = (float) PembelianKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->sum('sisa_hutang');
        $countHutangSupplier = PembelianKoperasi::where('status', 'Selesai')
            ->where('status_pembayaran', 'Belum_Lunas')
            ->count();

        $perPage = min(50, max(10, (int) $request->input('per_page', 20)));
        $paginated = $query->orderBy('tanggal', 'desc')->orderBy('id', 'desc')->paginate($perPage);

        $items = collect($paginated->items())->map(fn(PembelianKoperasi $pb) => $this->formatPembelian($pb));

        return response()->json([
            'success' => true,
            'data' => [
                'ringkasan' => [
                    'total_belanja_bulan_ini' => $totalBelanjaBulanIni,
                    'total_hutang_supplier' => $totalHutangSupplier,
                    'count_hutang_supplier' => $countHutangSupplier,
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
        $pb = PembelianKoperasi::with(['petugas', 'petugasPelunasan', 'details.produk'])->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $this->formatPembelian($pb, true),
        ]);
    }

    public function store(PembelianKoperasiRequest $request)
    {
        try {
            $foto = $request->hasFile('foto_faktur') ? $request->file('foto_faktur') : null;
            $pb = $this->koperasiService->simpanPembelian($request->validated(), $request->user()->id, $foto);

            return response()->json([
                'success' => true,
                'message' => "Faktur pembelian {$pb->nomor_faktur} berhasil disimpan dan stok bertambah.",
                'data' => $this->formatPembelian($pb, true),
            ], 201);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    public function lunasi(Request $request, int $id)
    {
        $validated = $request->validate([
            'metode_pelunasan' => 'required|in:Tunai_Kas,Transfer_Bank',
            'nominal_bayar' => 'nullable|numeric|min:0',
            'catatan_pelunasan' => 'nullable|string|max:255',
        ]);

        try {
            $pb = $this->koperasiService->lunasiHutangSupplier($id, $validated, $request->user()->id);

            return response()->json([
                'success' => true,
                'message' => "Hutang supplier faktur {$pb->nomor_faktur} berhasil dilunasi.",
                'data' => $this->formatPembelian($pb, true),
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    public function batal(Request $request, int $id)
    {
        $validated = $request->validate([
            'alasan' => 'required|string|max:255',
        ]);

        try {
            $pb = $this->koperasiService->batalPembelian($id, $validated['alasan'], $request->user()->id);

            return response()->json([
                'success' => true,
                'message' => "Faktur kulakan {$pb->nomor_faktur} berhasil dibatalkan.",
                'data' => $this->formatPembelian($pb),
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    public function update(PembelianKoperasiRequest $request, int $id)
    {
        try {
            $foto = $request->hasFile('foto_faktur') ? $request->file('foto_faktur') : null;
            $pb = $this->koperasiService->updatePembelian($id, $request->validated(), $request->user()->id, $foto);

            return response()->json([
                'success' => true,
                'message' => "Faktur pembelian {$pb->nomor_faktur} berhasil diperbarui.",
                'data' => $this->formatPembelian($pb, true),
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    public function destroy(Request $request, int $id)
    {
        try {
            $nomorFaktur = $this->koperasiService->hapusPembelian($id, $request->user()->id);

            return response()->json([
                'success' => true,
                'message' => "Faktur kulakan {$nomorFaktur} berhasil dihapus dan stok telah disesuaikan.",
            ]);
        } catch (\Throwable $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }
    }

    private function formatPembelian(PembelianKoperasi $pb, bool $includeDetails = false): array
    {
        $grandTotal = max(0, (float) $pb->total_nominal + (float) $pb->ongkir - (float) $pb->diskon);

        $payload = [
            'id' => $pb->id,
            'nomor_faktur' => $pb->nomor_faktur,
            'nomor_faktur_supplier' => $pb->nomor_faktur_supplier,
            'supplier' => $pb->supplier,
            'tanggal' => $pb->tanggal?->format('Y-m-d H:i:s'),
            'petugas_nama' => $pb->petugas?->name ?? '-',
            'total_item' => (int) $pb->total_item,
            'total_nominal' => (float) $pb->total_nominal,
            'ongkir' => (float) $pb->ongkir,
            'diskon' => (float) $pb->diskon,
            'grand_total' => $grandTotal,
            'metode_pembayaran' => $pb->metode_pembayaran,
            'nominal_bayar' => (float) $pb->nominal_bayar,
            'sisa_hutang' => (float) $pb->sisa_hutang,
            'status_pembayaran' => $pb->status_pembayaran,
            'tanggal_jatuh_tempo' => $pb->tanggal_jatuh_tempo ? (string) $pb->tanggal_jatuh_tempo : null,
            'tanggal_pelunasan' => $pb->tanggal_pelunasan?->format('Y-m-d H:i:s'),
            'metode_pelunasan' => $pb->metode_pelunasan,
            'petugas_pelunasan_nama' => $pb->petugasPelunasan?->name,
            'foto_faktur_url' => $pb->foto_faktur ? asset('storage/' . $pb->foto_faktur) : null,
            'status' => $pb->status,
            'catatan' => $pb->catatan,
        ];

        if ($includeDetails) {
            $payload['details'] = $pb->details->map(fn($d) => [
                'id' => $d->id,
                'produk_id' => $d->produk_id,
                'kode_produk' => $d->kode_produk,
                'nama_produk' => $d->nama_produk,
                'satuan' => $d->satuan,
                'jumlah' => (int) $d->jumlah,
                'harga_beli_satuan' => (float) $d->harga_beli_satuan,
                'harga_jual_satuan' => (float) $d->harga_jual_satuan,
                'subtotal' => (float) $d->subtotal,
            ])->values()->all();
        }

        return $payload;
    }
}
