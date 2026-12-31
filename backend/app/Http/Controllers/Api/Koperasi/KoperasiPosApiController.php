<?php

namespace App\Http\Controllers\Api\Koperasi;

use App\Http\Controllers\Controller;
use App\Http\Requests\Koperasi\TransaksiKasirRequest;
use App\Models\Koperasi\KategoriProduk;
use App\Models\Koperasi\PaketKoperasi;
use App\Models\Koperasi\PenjualanKoperasi;
use App\Models\Koperasi\ProdukKoperasi;
use App\Models\Murid;
use App\Models\Tabungan\Tabungan;
use App\Models\Ustadz;
use App\Services\Koperasi\KoperasiService;
use Illuminate\Http\Request;

class KoperasiPosApiController extends Controller
{
    public function __construct(protected KoperasiService $koperasiService) {}

    /**
     * Katalog lengkap untuk layar POS Kasir (Kategori, Produk Aktif, Paket Bundling Aktif)
     */
    public function getKatalog(Request $request)
    {
        $kategoris = KategoriProduk::where('is_active', true)
            ->orderBy('nama_kategori')
            ->get()
            ->map(fn($k) => [
                'id' => $k->id,
                'nama_kategori' => $k->nama_kategori,
                'slug' => $k->slug,
                'is_active' => (bool) $k->is_active,
            ]);

        $produks = ProdukKoperasi::with('kategori')
            ->where('status', 'Aktif')
            ->orderBy('nama_produk')
            ->get()
            ->map(fn(ProdukKoperasi $p) => [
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
                'foto_url' => $p->foto_url,
            ]);

        $pakets = PaketKoperasi::with(['level', 'tingkat', 'items.produk'])
            ->where('is_active', true)
            ->orderBy('nama_paket')
            ->get()
            ->map(fn(PaketKoperasi $pkt) => [
                'id' => $pkt->id,
                'kode_paket' => $pkt->kode_paket,
                'nama_paket' => $pkt->nama_paket,
                'tingkat_id' => $pkt->tingkat_id,
                'tingkat_nama' => $pkt->tingkat?->nama_tingkat ?? null,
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
                ]),
            ]);

        return response()->json([
            'success' => true,
            'data' => [
                'kategoris' => $kategoris,
                'produks' => $produks,
                'pakets' => $pakets,
            ],
        ]);
    }

    /**
     * Cari Produk atau Paket berdasarkan Barcode / SKU
     */
    public function cariBarcode(Request $request)
    {
        $barcode = trim((string) ($request->barcode ?? $request->q ?? ''));
        if ($barcode === '') {
            return response()->json([
                'success' => false,
                'message' => 'Kode barcode tidak boleh kosong.',
            ], 422);
        }

        $produk = ProdukKoperasi::with('kategori')
            ->where('kode_produk', $barcode)
            ->where('status', 'Aktif')
            ->first();

        if ($produk) {
            return response()->json([
                'success' => true,
                'tipe' => 'Produk',
                'data' => [
                    'id' => $produk->id,
                    'kode' => $produk->kode_produk,
                    'nama' => $produk->nama_produk,
                    'satuan' => $produk->satuan,
                    'harga_jual' => (float) $produk->harga_jual,
                    'stok' => (int) $produk->stok,
                    'foto_url' => $produk->foto_url,
                    'kategori' => $produk->kategori?->nama_kategori ?? '-',
                ],
            ]);
        }

        $paket = PaketKoperasi::with(['level', 'items.produk'])
            ->where('kode_paket', $barcode)
            ->where('is_active', true)
            ->first();

        if ($paket) {
            return response()->json([
                'success' => true,
                'tipe' => 'Paket_Bundling',
                'data' => [
                    'id' => $paket->id,
                    'kode' => $paket->kode_paket,
                    'nama' => $paket->nama_paket,
                    'satuan' => 'paket',
                    'harga_jual' => (float) $paket->harga_paket,
                    'stok' => (int) $paket->stok_tersedia,
                    'foto_url' => $paket->foto_url,
                    'level' => $paket->level?->nama_level ?? 'Semua Kelas',
                    'items_count' => $paket->items->count(),
                ],
            ]);
        }

        return response()->json([
            'success' => false,
            'message' => "Barcode '{$barcode}' tidak ditemukan di katalog aktif.",
        ], 404);
    }

    /**
     * Cari Pelanggan Murid / Ustadz + Saldo Tabungan & Info Piutang
     */
    public function cariPelanggan(Request $request)
    {
        $tipe = $request->input('tipe', 'Murid');
        $q = trim((string) $request->input('q', ''));

        if ($q === '') {
            return response()->json(['success' => true, 'data' => []]);
        }

        if ($tipe === 'Murid') {
            $murids = Murid::with(['ruangans.level', 'ruanganMasuk.level'])
                ->where(function ($query) use ($q) {
                    $query->where('nism', 'like', "%{$q}%")
                        ->orWhere('nama_lengkap', 'like', "%{$q}%");
                })
                ->limit(15)
                ->get();

            $results = $murids->map(function (Murid $m) {
                $kelas = $m->ruangans->first()?->nama_ruangan ?? ($m->ruanganMasuk?->nama_ruangan ?? '-');
                $levelId = $m->ruangans->first()?->level_id ?? ($m->ruanganMasuk?->level_id ?? null);
                $levelNama = $m->ruangans->first()?->level?->nama_level ?? ($m->ruanganMasuk?->level?->nama_level ?? '-');

                $tabungan = Tabungan::where('murid_id', $m->id)->where('status', 'Aktif')->first();
                $hutangQuery = PenjualanKoperasi::where('murid_id', $m->id)
                    ->where('status', 'Selesai')
                    ->where('status_pembayaran', 'Belum_Lunas');
                $hutangCount = (clone $hutangQuery)->count();
                $totalHutang = (float) (clone $hutangQuery)->sum('total_akhir');

                return [
                    'id' => $m->id,
                    'tipe' => 'Murid',
                    'nama' => $m->nama_lengkap,
                    'identitas' => 'NISM: ' . ($m->nism ?: '-'),
                    'kelas' => $kelas,
                    'level_id' => $levelId,
                    'level_nama' => $levelNama,
                    'foto_url' => $m->foto ? asset('storage/' . $m->foto) : null,
                    'ada_tabungan' => (bool) $tabungan,
                    'saldo_tabungan' => $tabungan ? (float) $tabungan->saldo : 0.0,
                    'nomor_rekening' => $tabungan?->nomor_rekening,
                    'ada_hutang' => $hutangCount > 0,
                    'total_hutang' => $totalHutang,
                    'count_hutang' => $hutangCount,
                ];
            });

            return response()->json(['success' => true, 'data' => $results]);
        }

        $ustadzs = Ustadz::where(function ($query) use ($q) {
            $query->where('nigm', 'like', "%{$q}%")
                ->orWhere('nama_lengkap', 'like', "%{$q}%");
        })
            ->limit(15)
            ->get();

        $results = $ustadzs->map(function (Ustadz $u) {
            $tabungan = Tabungan::where('ustadz_id', $u->id)->where('status', 'Aktif')->first();
            $hutangQuery = PenjualanKoperasi::where('ustadz_id', $u->id)
                ->where('status', 'Selesai')
                ->where('status_pembayaran', 'Belum_Lunas');
            $hutangCount = (clone $hutangQuery)->count();
            $totalHutang = (float) (clone $hutangQuery)->sum('total_akhir');

            return [
                'id' => $u->id,
                'tipe' => 'Ustadz',
                'nama' => $u->nama_lengkap,
                'identitas' => 'NIGM: ' . ($u->nigm ?: '-'),
                'kelas' => 'Dewan Asatidz',
                'level_id' => null,
                'level_nama' => null,
                'foto_url' => $u->foto ? asset('storage/' . $u->foto) : null,
                'ada_tabungan' => (bool) $tabungan,
                'saldo_tabungan' => $tabungan ? (float) $tabungan->saldo : 0.0,
                'nomor_rekening' => $tabungan?->nomor_rekening,
                'ada_hutang' => $hutangCount > 0,
                'total_hutang' => $totalHutang,
                'count_hutang' => $hutangCount,
            ];
        });

        return response()->json(['success' => true, 'data' => $results]);
    }

    /**
     * Paket rekomendasi sesuai level kelas murid
     */
    public function getPaketRekomendasi(Request $request)
    {
        $levelId = $request->input('level_id');
        if (!$levelId) {
            return response()->json(['success' => true, 'data' => []]);
        }

        $pakets = PaketKoperasi::with(['level', 'items.produk'])
            ->where('is_active', true)
            ->where('level_id', $levelId)
            ->get()
            ->map(fn(PaketKoperasi $p) => [
                'id' => $p->id,
                'kode_paket' => $p->kode_paket,
                'nama_paket' => $p->nama_paket,
                'harga_paket' => (float) $p->harga_paket,
                'stok_tersedia' => (int) $p->stok_tersedia,
                'foto_url' => $p->foto_url,
                'items_count' => $p->items->count(),
                'level_nama' => $p->level?->nama_level ?? '-',
            ]);

        return response()->json(['success' => true, 'data' => $pakets]);
    }

    /**
     * Eksekusi Checkout Transaksi Kasir POS
     */
    public function checkout(TransaksiKasirRequest $request)
    {
        try {
            $penjualan = $this->koperasiService->checkoutPenjualan(
                $request->validated(),
                $request->user()->id
            );

            return response()->json([
                'success' => true,
                'message' => "Transaksi {$penjualan->nomor_nota} berhasil diproses.",
                'data' => $this->formatNotaPayload($penjualan),
            ], 200);
        } catch (\Throwable $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 422);
        }
    }

    /**
     * Payload Struk Kasir untuk Thermal Printer & Preview
     */
    public function getStruk(int $id)
    {
        $penjualan = PenjualanKoperasi::with([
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
            'data' => $this->formatNotaPayload($penjualan),
        ]);
    }

    private function formatNotaPayload(PenjualanKoperasi $p): array
    {
        return [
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
        ];
    }
}
