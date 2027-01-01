<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Models\Koperasi\KategoriProduk;
use App\Models\Koperasi\MutasiStokKoperasi;
use App\Models\Koperasi\PaketKoperasi;
use App\Models\Koperasi\ProdukKoperasi;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class KoperasiInventarisApiController extends Controller
{
    public function getKategori()
    {
        $kategoris = KategoriProduk::withCount('produks')
            ->orderBy('nama_kategori')
            ->get()
            ->map(fn($k) => [
                'id' => $k->id,
                'nama_kategori' => $k->nama_kategori,
                'slug' => $k->slug,
                'keterangan' => $k->keterangan ?? $k->deskripsi ?? null,
                'is_active' => (bool) $k->is_active,
                'produks_count' => (int) ($k->produks_count ?? 0),
            ]);

        return response()->json(['success' => true, 'data' => $kategoris]);
    }

    public function storeKategori(Request $request)
    {
        $validated = $request->validate([
            'nama_kategori' => 'required|string|max:100|unique:kategori_produks,nama_kategori',
            'keterangan' => 'nullable|string|max:255',
            'is_active' => 'nullable|boolean',
        ]);

        $kategori = KategoriProduk::create([
            'nama_kategori' => trim($validated['nama_kategori']),
            'slug' => Str::slug($validated['nama_kategori']),
            'keterangan' => $validated['keterangan'] ?? null,
            'is_active' => array_key_exists('is_active', $validated) ? (bool) $validated['is_active'] : true,
        ]);

        return response()->json([
            'success' => true,
            'message' => "Kategori '{$kategori->nama_kategori}' berhasil ditambahkan.",
            'data' => [
                'id' => $kategori->id,
                'nama_kategori' => $kategori->nama_kategori,
                'slug' => $kategori->slug,
                'keterangan' => $kategori->keterangan,
                'is_active' => (bool) $kategori->is_active,
                'produks_count' => 0,
            ],
        ], 201);
    }

    public function updateKategori(Request $request, int $id)
    {
        $kategori = KategoriProduk::withCount('produks')->findOrFail($id);

        $validated = $request->validate([
            'nama_kategori' => 'required|string|max:100|unique:kategori_produks,nama_kategori,' . $kategori->id,
            'keterangan' => 'nullable|string|max:255',
            'is_active' => 'nullable|boolean',
        ]);

        $kategori->update([
            'nama_kategori' => trim($validated['nama_kategori']),
            'slug' => Str::slug($validated['nama_kategori']),
            'keterangan' => $validated['keterangan'] ?? null,
            'is_active' => array_key_exists('is_active', $validated)
                ? (bool) $validated['is_active']
                : $kategori->is_active,
        ]);

        return response()->json([
            'success' => true,
            'message' => "Kategori '{$kategori->nama_kategori}' berhasil diperbarui.",
            'data' => [
                'id' => $kategori->id,
                'nama_kategori' => $kategori->nama_kategori,
                'slug' => $kategori->slug,
                'keterangan' => $kategori->keterangan,
                'is_active' => (bool) $kategori->is_active,
                'produks_count' => (int) ($kategori->produks_count ?? 0),
            ],
        ]);
    }

    public function destroyKategori(int $id)
    {
        $kategori = KategoriProduk::withCount('produks')->findOrFail($id);

        if ($kategori->produks_count > 0) {
            return response()->json([
                'success' => false,
                'message' => "Kategori '{$kategori->nama_kategori}' tidak dapat dihapus karena masih digunakan oleh {$kategori->produks_count} produk.",
            ], 422);
        }

        $nama = $kategori->nama_kategori;
        $kategori->delete();

        return response()->json([
            'success' => true,
            'message' => "Kategori '{$nama}' berhasil dihapus.",
        ]);
    }

    public function toggleKategori(int $id)
    {
        $kategori = KategoriProduk::findOrFail($id);
        $kategori->update(['is_active' => !$kategori->is_active]);

        return response()->json([
            'success' => true,
            'message' => 'Status kategori berhasil diperbarui.',
            'data' => [
                'id' => $kategori->id,
                'is_active' => (bool) $kategori->is_active,
            ],
        ]);
    }

    public function getProduk(Request $request)
    {
        $query = ProdukKoperasi::with('kategori');

        if ($request->filled('kategori_id')) {
            $query->where('kategori_id', $request->kategori_id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        if ($request->filled('stok_filter')) {
            if ($request->stok_filter === 'menipis') {
                $query->whereRaw('stok <= stok_minimum');
            } elseif ($request->stok_filter === 'habis') {
                $query->where('stok', '<=', 0);
            }
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->search);
            $query->where(function ($q) use ($search) {
                $q->where('nama_produk', 'like', "%{$search}%")
                    ->orWhere('kode_produk', 'like', "%{$search}%");
            });
        }

        $produks = $query->orderBy('nama_produk')->get()->map(fn(ProdukKoperasi $p) => $this->formatProduk($p));

        return response()->json(['success' => true, 'data' => $produks]);
    }

    public function storeProduk(Request $request)
    {
        $validated = $request->validate([
            'kategori_id' => 'required|exists:kategori_produks,id',
            'kode_produk' => 'nullable|string|max:60|unique:produk_koperasis,kode_produk',
            'nama_produk' => 'required|string|max:150',
            'satuan' => 'required|string|max:30',
            'harga_beli' => 'required|numeric|min:0',
            'harga_jual' => 'required|numeric|min:0',
            'stok' => 'nullable|integer|min:0',
            'stok_minimum' => 'nullable|integer|min:0',
            'status' => 'nullable|in:Aktif,Nonaktif',
            'foto' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:2048',
            'keterangan' => 'nullable|string|max:500',
        ]);

        if (empty($validated['kode_produk'])) {
            $validated['kode_produk'] = ProdukKoperasi::generateBarcode($validated['kategori_id']);
        }

        $validated['status'] = $validated['status'] ?? 'Aktif';
        $validated['stok'] = (int) ($validated['stok'] ?? 0);
        $validated['stok_minimum'] = (int) ($validated['stok_minimum'] ?? 5);

        if ($request->hasFile('foto')) {
            $validated['foto'] = $request->file('foto')->store('uploads/koperasi/produk', 'public');
        }

        $produk = ProdukKoperasi::create($validated);

        if ($produk->stok > 0) {
            MutasiStokKoperasi::create([
                'produk_id' => $produk->id,
                'jenis_mutasi' => 'Stok_Awal',
                'jumlah' => $produk->stok,
                'stok_sebelum' => 0,
                'stok_sesudah' => $produk->stok,
                'referensi' => 'SALDO-AWAL',
                'keterangan' => "Saldo stok awal produk baru ({$produk->stok} {$produk->satuan})",
                'petugas_id' => $request->user()->id,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => "Produk '{$produk->nama_produk}' berhasil ditambahkan.",
            'data' => $this->formatProduk($produk->load('kategori')),
        ], 201);
    }

    public function updateProduk(Request $request, int $id)
    {
        $produk = ProdukKoperasi::findOrFail($id);

        $validated = $request->validate([
            'kategori_id' => 'required|exists:kategori_produks,id',
            'kode_produk' => 'nullable|string|max:60|unique:produk_koperasis,kode_produk,' . $produk->id,
            'nama_produk' => 'required|string|max:150',
            'satuan' => 'required|string|max:30',
            'harga_beli' => 'required|numeric|min:0',
            'harga_jual' => 'required|numeric|min:0',
            'stok_minimum' => 'nullable|integer|min:0',
            'status' => 'nullable|in:Aktif,Nonaktif',
            'foto' => 'nullable|image|mimes:jpeg,png,jpg,webp|max:2048',
            'keterangan' => 'nullable|string|max:500',
        ]);

        if ($request->hasFile('foto')) {
            if ($produk->foto && Storage::disk('public')->exists($produk->foto)) {
                Storage::disk('public')->delete($produk->foto);
            }
            $validated['foto'] = $request->file('foto')->store('uploads/koperasi/produk', 'public');
        }

        $produk->update($validated);

        return response()->json([
            'success' => true,
            'message' => "Produk '{$produk->nama_produk}' berhasil diperbarui.",
            'data' => $this->formatProduk($produk->fresh('kategori')),
        ]);
    }

    public function toggleProduk(int $id)
    {
        $produk = ProdukKoperasi::findOrFail($id);
        $nextStatus = $produk->status === 'Aktif' ? 'Nonaktif' : 'Aktif';
        $produk->update(['status' => $nextStatus]);

        return response()->json([
            'success' => true,
            'message' => "Status produk '{$produk->nama_produk}' diubah menjadi {$nextStatus}.",
            'data' => $this->formatProduk($produk->fresh('kategori')),
        ]);
    }

    public function getPaket(Request $request)
    {
        $query = PaketKoperasi::with(['level', 'tingkat', 'items.produk']);

        if ($request->filled('search')) {
            $search = trim((string) $request->search);
            $query->where(function ($q) use ($search) {
                $q->where('nama_paket', 'like', "%{$search}%")
                    ->orWhere('kode_paket', 'like', "%{$search}%");
            });
        }

        $pakets = $query->orderBy('nama_paket')->get()->map(fn(PaketKoperasi $pkt) => [
            'id' => $pkt->id,
            'kode_paket' => $pkt->kode_paket,
            'nama_paket' => $pkt->nama_paket,
            'tingkat_id' => $pkt->tingkat_id,
            'tingkat_nama' => $pkt->tingkat?->nama_tingkat,
            'level_id' => $pkt->level_id,
            'level_nama' => $pkt->level?->nama_level ?? 'Semua Kelas',
            'harga_paket' => (float) $pkt->harga_paket,
            'total_hpp_komponen' => (float) $pkt->total_hpp_komponen,
            'stok_tersedia' => (int) $pkt->stok_tersedia,
            'foto_url' => $pkt->foto_url,
            'is_active' => (bool) $pkt->is_active,
            'items_count' => $pkt->items->count(),
            'items' => $pkt->items->map(fn($it) => [
                'produk_id' => $it->produk_id,
                'nama_produk' => $it->produk?->nama_produk ?? '-',
                'satuan' => $it->produk?->satuan ?? 'pcs',
                'jumlah' => (int) $it->jumlah,
                'stok_saat_ini' => (int) ($it->produk?->stok ?? 0),
            ])->values()->all(),
        ]);

        return response()->json(['success' => true, 'data' => $pakets]);
    }

    private function formatProduk(ProdukKoperasi $p): array
    {
        return [
            'id' => $p->id,
            'kategori_id' => $p->kategori_id,
            'kategori' => $p->kategori?->nama_kategori ?? '-',
            'kode_produk' => $p->kode_produk,
            'nama_produk' => $p->nama_produk,
            'satuan' => $p->satuan,
            'harga_beli' => (float) $p->harga_beli,
            'harga_jual' => (float) $p->harga_jual,
            'stok' => (int) $p->stok,
            'stok_minimum' => (int) $p->stok_minimum,
            'is_stok_menipis' => (bool) $p->is_stok_menipis,
            'margin_laba' => (float) $p->margin_laba,
            'status' => $p->status,
            'keterangan' => $p->keterangan ?? $p->deskripsi ?? null,
            'foto_url' => $p->foto_url,
        ];
    }
}
