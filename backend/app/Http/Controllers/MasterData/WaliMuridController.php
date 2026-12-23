<?php

namespace App\Http\Controllers\MasterData;

use App\Http\Controllers\Controller;

use App\Http\Requests\MasterData\WaliMuridRequest;
use App\Models\Kampung;
use App\Models\TahunPelajaran;
use App\Models\User;
use App\Models\WaliMurid;
use App\Repositories\MuridRuanganRepository;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Spatie\Permission\Models\Role;

class WaliMuridController extends Controller
{
    protected $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function index(Request $request)
    {
        $search = $request->input('search');
        $filterKampung = $request->input('kampung_id');
        $filterAkun = $request->input('account_status');

        $walis = WaliMurid::with(['kampung', 'user'])->withCount('murids')
            ->when($filterKampung, function ($query, $filterKampung) {
                return $query->where('kampung_id', $filterKampung);
            })
            ->when($filterAkun === 'has_account', function ($query) {
                return $query->whereNotNull('user_id');
            })
            ->when($filterAkun === 'no_account', function ($query) {
                return $query->whereNull('user_id');
            })
            ->when($filterAkun === 'inactive_account', function ($query) {
                return $query->whereHas('user', fn($u) => $u->where('is_active', false));
            })
            ->when($search, function ($query, $search) {
                $searchHash = hash_sensitive($search);
                return $query->where(function ($sub) use ($search, $searchHash) {
                    $sub->where('nama_kepala_keluarga', 'like', "%{$search}%")
                        ->orWhere('no_kk_hash', $searchHash)
                        ->orWhere('no_registrasi', 'like', "%{$search}%")
                        ->orWhereHas('user', function ($u) use ($search) {
                            $u->where('username', 'like', "%{$search}%")
                                ->orWhere('email', 'like', "%{$search}%");
                        });
                });
            })
            ->orderBy('no_registrasi', 'desc')
            ->paginate(12)
            ->withQueryString();

        $kampungs = Kampung::orderBy('kode', 'asc')->get();
        $totalTanpaAkun = WaliMurid::where('is_active', true)->whereNull('user_id')->count();

        return view('wali-murid.index', compact('walis', 'kampungs', 'filterKampung', 'filterAkun', 'totalTanpaAkun'));
    }

    public function show($id)
    {
        $wali = WaliMurid::with(['kampung', 'murids', 'user'])->findOrFail($id);
        return view('wali-murid.show', compact('wali'));
    }

    public function linkAnak(Request $request, $id)
    {
        $request->validate([
            'nism' => 'required|string'
        ]);

        $wali = WaliMurid::findOrFail($id);
        $murid = \App\Models\Murid::with('waliMurid')->where('nism', $request->nism)->first();

        if (!$murid) {
            return back()->with('error', 'NISM "' . $request->nism . '" tidak ditemukan. Pastikan data murid sudah diinput di menu Murid.');
        }

        if ($murid->wali_murid_id == $wali->id) {
            return back()->with('warning', 'Murid atas nama ' . $murid->nama_lengkap . ' sudah berada di dalam daftar Keluarga Anda ini.');
        }

        if ($murid->wali_murid_id != null && $murid->wali_murid_id != $wali->id) {
            // Lebih ringkas karena sudah pakai nama_kepala_keluarga
            $namaWaliLama = $murid->waliMurid->nama_kepala_keluarga;

            return back()->with('error', 'Gagal! Murid ' . $murid->nama_lengkap . ' sudah terdaftar di KK Keluarga Bpk/Ibu ' . ($namaWaliLama ?: 'Lainnya') . '. Silakan ubah langsung di Data Murid jika ingin memindahkannya.');
        }

        $murid->wali_murid_id = $wali->id;
        $murid->save();

        return back()->with('success', 'Murid atas nama ' . $murid->nama_lengkap . ' berhasil ditautkan ke keluarga ini!');
    }

    public function unlinkAnak($id, $murid_id)
    {
        $murid = \App\Models\Murid::findOrFail($murid_id);

        if ($murid->wali_murid_id == $id) {
            $murid->wali_murid_id = null;
            $murid->save();

            return back()->with('success', 'Tautan murid atas nama ' . $murid->nama_lengkap . ' berhasil dilepas dari Kartu Keluarga ini.');
        }

        return back()->with('error', 'Validasi gagal: Murid tidak terdaftar di KK ini.');
    }

    public function create()
    {
        $kampungs = Kampung::orderBy('nama_kampung', 'asc')->get();
        return view('wali-murid.form', compact('kampungs'));
    }

    public function store(WaliMuridRequest $request)
    {
        $data = $request->validated();
        $data['is_asatidz'] = $request->has('is_asatidz');
        $data['is_active']  = $request->has('is_active');

        WaliMurid::create($data);
        return redirect()->route('wali-murid.index')->with('success', 'Data Keluarga berhasil ditambahkan!');
    }

    public function edit($id)
    {
        $wali = WaliMurid::withCount('murids')->findOrFail($id);
        $kampungs = Kampung::orderBy('nama_kampung', 'asc')->get();
        return view('wali-murid.form', compact('wali', 'kampungs'));
    }

    public function update(WaliMuridRequest $request, $id)
    {
        $wali = WaliMurid::with('user')->findOrFail($id);

        $data = $request->validated();
        $data['is_asatidz'] = $request->has('is_asatidz');
        $data['is_active']  = $request->has('is_active');

        DB::transaction(function () use ($wali, $data) {
            $wali->update($data);

            // Sinkronkan nama & status aktif ke akun User terkait
            if ($wali->user) {
                $userUpdates = [
                    'name'      => $wali->nama_kepala_keluarga,
                    'is_active' => (bool) $wali->is_active,
                ];
                $wali->user->update($userUpdates);

                if (!$wali->is_active) {
                    $wali->user->tokens()->delete();
                }
            }
        });

        return redirect()->route('wali-murid.index')->with('success', 'Data Keluarga berhasil diperbarui!');
    }

    public function destroy(Request $request, $id)
    {
        $wali = WaliMurid::with('user')->findOrFail($id);
        $jumlahAnak = $wali->murids()->count();

        if ($jumlahAnak > 0) {
            $pesan = "Tidak dapat menghapus Wali Murid karena masih terhubung dengan {$jumlahAnak} data murid. Lepas atau pindahkan tautan murid terlebih dahulu.";
            if ($request->wantsJson()) {
                return response()->json([
                    'status'  => 'error',
                    'message' => $pesan,
                ], 422);
            }

            return back()->with('error', $pesan);
        }

        DB::beginTransaction();
        try {
            $linkedUser = $wali->user;
            $wali->delete();

            // Nonaktifkan & cabut token akun User bila hanya memiliki role wali-murid
            if ($linkedUser) {
                $linkedUser->tokens()->delete();
                $otherRoles = $linkedUser->getRoleNames()->reject(fn($r) => $r === 'wali-murid');
                if ($otherRoles->isEmpty()) {
                    $linkedUser->update(['is_active' => false]);
                }
            }

            DB::commit();

            if ($request->wantsJson()) {
                return response()->json([
                    'status'   => 'success',
                    'message'  => 'Data Wali Murid berhasil dihapus!',
                    'redirect' => route('wali-murid.index'),
                ], 200);
            }

            return redirect()->route('wali-murid.index')->with('success', 'Data Wali Murid berhasil dihapus!');
        } catch (\Exception $e) {
            DB::rollBack();

            if ($request->wantsJson()) {
                return response()->json([
                    'status'  => 'error',
                    'message' => 'Gagal menghapus data: ' . $e->getMessage(),
                ], 500);
            }

            return back()->with('error', 'Gagal menghapus data: ' . $e->getMessage());
        }
    }

    public function searchKk(Request $request)
    {
        $no_kk = $request->query('no_kk');
        $wali = WaliMurid::with('kampung')->whereNoKk($no_kk)->first();

        if ($wali) {
            return response()->json([
                'status' => 'success',
                'data' => [
                    'id'          => $wali->id,
                    'no_kk'       => $wali->no_kk,
                    'nama_kepala' => $wali->nama_kepala_keluarga, // Diubah
                    'kampung'     => $wali->kampung->nama_kampung ?? '-'
                ]
            ]);
        }

        return response()->json(['status' => 'not_found']);
    }

    public function modalImport()
    {
        return view('wali-murid.import');
    }

    public function template()
    {
        $headers = [
            "Content-type"        => "text/csv",
            "Content-Disposition" => "attachment; filename=template_import_wali_murid.csv",
            "Pragma"              => "no-cache",
            "Cache-Control"       => "must-revalidate, post-check=0, pre-check=0",
            "Expires"             => "0"
        ];

        // Struktur CSV yang jauh lebih ringkas
        $columns = [
            'id',
            'no_kk',
            'kepala_keluarga',
            'nama_kepala_keluarga',
            'no_hp',
            'alamat_detail',
            'kampung_id',
            'is_asatidz',
            'is_active'
        ];

        $callback = function () use ($columns) {
            $file = fopen('php://output', 'w');
            fputcsv($file, $columns);

            fputcsv($file, [
                '',
                '3501234567890123',
                'Ayah',
                'Ahmad Fulan',
                '08123456789',
                'Jl. Mawar No. 2 RT 01',
                '10',
                '0',
                '1'
            ]);

            fclose($file);
        };

        return response()->stream($callback, 200, $headers);
    }

    public function import(Request $request)
    {
        $request->validate([
            'file_import' => 'required|mimes:csv,txt|max:2048'
        ], [
            'file_import.required' => 'Pilih file CSV terlebih dahulu.',
            'file_import.mimes'    => 'Format file harus berupa CSV.'
        ]);

        $file = $request->file('file_import');

        $barisPertama = fgets(fopen($file->path(), 'r'));
        $delimiter = strpos($barisPertama, ';') !== false ? ';' : ',';

        $handle = fopen($file->path(), 'r');
        $header = fgetcsv($handle, 1000, $delimiter);

        $berhasil = 0;
        $gagal_kolom = 0;
        $gagal_kampung = 0;

        DB::beginTransaction();
        try {
            $cleanNull = function ($value) {
                $trimmed = trim($value);
                if ($trimmed === '' || strtolower($trimmed) === 'null' || $trimmed === '-') {
                    return null;
                }
                return $trimmed;
            };

            while (($row = fgetcsv($handle, 1000, $delimiter)) !== false) {

                $row = array_filter($row, function ($value) {
                    return $value !== null;
                });

                // Syarat kolom berkurang karena data biologis dihapus (sekarang 9 kolom)
                if (count($row) < 9) {
                    $gagal_kolom++;
                    continue;
                }

                $id                   = $cleanNull($row[0]);
                $no_kk                = $cleanNull($row[1]);

                $inputKepala = strtolower(trim($row[2]));
                if (in_array($inputKepala, ['wali', 'wali lainnya', 'wali lain'])) {
                    $kepala_keluarga = 'Wali';
                } elseif ($inputKepala === 'ibu') {
                    $kepala_keluarga = 'Ibu';
                } else {
                    $kepala_keluarga = 'Ayah';
                }

                $nama_kepala_keluarga = $cleanNull($row[3]);
                $no_hp                = $cleanNull($row[4]);
                $alamat_detail        = $cleanNull($row[5]);
                $kampung_id           = trim($row[6]);

                $is_asatidz           = in_array(strtolower(trim($row[7])), ['1', 'true', 'ya', 'y']) ? true : false;
                $is_active            = in_array(strtolower(trim($row[8])), ['0', 'false', 'tidak', 't', 'n']) ? false : true;

                $kampungEksis = \App\Models\Kampung::where('id', $kampung_id)->exists();
                if (!$kampungEksis) {
                    $gagal_kampung++;
                    continue;
                }

                $wali = null;

                if (!empty($id)) {
                    $wali = WaliMurid::find($id);
                    if (!$wali) {
                        $wali = new WaliMurid();
                        $wali->id = $id;
                    }
                } else {
                    if (!empty($no_kk)) {
                        $wali = WaliMurid::whereNoKk($no_kk)->first();
                    }

                    if (!$wali) {
                        $wali = new WaliMurid();
                    }
                }

                $wali->no_kk                = $no_kk;
                $wali->kepala_keluarga      = $kepala_keluarga;
                $wali->nama_kepala_keluarga = $nama_kepala_keluarga;
                $wali->no_hp                = $no_hp;
                $wali->alamat_detail        = $alamat_detail;
                $wali->kampung_id           = $kampung_id;
                $wali->is_asatidz           = $is_asatidz;
                $wali->is_active            = $is_active;

                $wali->save();
                $berhasil++;
            }

            DB::commit();
            fclose($handle);

            $pesan = "Import Selesai! Berhasil: $berhasil data.";
            if ($gagal_kolom > 0) $pesan .= " Gagal/Format Kolom Rusak: $gagal_kolom baris.";
            if ($gagal_kampung > 0) $pesan .= " Gagal/ID Kampung Tidak Ditemukan: $gagal_kampung baris.";

            return redirect()->route('wali-murid.index')->with('success', $pesan);
        } catch (\Exception $e) {
            DB::rollBack();
            fclose($handle);
            return redirect()->route('wali-murid.index')->withErrors(['file_import' => 'Terjadi kesalahan sistem saat import. Error: ' . $e->getMessage()]);
        }
    }

    /**
     * Cetak Data Wali Murid Aktif per Kode Kampung beserta Putra-Putri & Ruangannya
     */
    public function cetak(Request $request)
    {
        $kampung_id = $request->query('kampung_id');
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $groupedWalis = $this->muridRuanganRepo->getWaliMuridAktifGroupedByKampung($tahunAktif?->id, $kampung_id);
        $filterKampung = $kampung_id ? Kampung::find($kampung_id) : null;

        return view('cetak-baru.cetak-wali-murid', compact('groupedWalis', 'tahunAktif', 'filterKampung'));
    }

    /**
     * Cetak Formulir Keabsahan Data Wali Murid & Anak (Satuan atau Massal per Filter)
     */
    public function cetakKeabsahan(Request $request, $id = null)
    {
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $tahunId = $tahunAktif?->id;

        $ruanganLoader = function ($q) use ($tahunId) {
            $q->with('level');
            if ($tahunId) {
                $q->where('murid_ruangans.tahun_pelajaran_id', $tahunId);
            }
        };

        if ($id !== null) {
            $wali = WaliMurid::with([
                'kampung',
                'user',
                'murids' => function ($mq) use ($ruanganLoader) {
                    $mq->orderBy('nama_lengkap', 'asc')
                        ->with(['ruangans' => $ruanganLoader, 'ruanganMasuk.level']);
                },
            ])->findOrFail($id);

            $walis = collect([$wali]);
            $filterKampung = $wali->kampung;
            $isSingle = true;
        } else {
            $kampungId = $request->query('kampung_id');
            $search = $request->query('search');

            $walis = WaliMurid::with([
                'kampung',
                'user',
                'murids' => function ($mq) use ($ruanganLoader) {
                    $mq->where('status', 'Aktif')
                        ->orderBy('nama_lengkap', 'asc')
                        ->with(['ruangans' => $ruanganLoader, 'ruanganMasuk.level']);
                },
            ])
                ->where('is_active', true)
                ->when($kampungId, fn($q) => $q->where('kampung_id', $kampungId))
                ->when($search, function ($query, $search) {
                    $searchHash = hash_sensitive($search);
                    return $query->where(function ($sub) use ($search, $searchHash) {
                        $sub->where('nama_kepala_keluarga', 'like', "%{$search}%")
                            ->orWhere('no_kk_hash', $searchHash)
                            ->orWhere('no_registrasi', 'like', "%{$search}%");
                    });
                })
                ->whereHas('murids', fn($mq) => $mq->where('status', 'Aktif'))
                ->leftJoin('kampungs', 'wali_murids.kampung_id', '=', 'kampungs.id')
                ->select('wali_murids.*')
                ->orderBy('kampungs.kode', 'asc')
                ->orderBy('wali_murids.nama_kepala_keluarga', 'asc')
                ->get();

            $filterKampung = $kampungId ? Kampung::find($kampungId) : null;
            $isSingle = false;
        }

        return view(
            'cetak-baru.cetak-formulir-keabsahan-wali',
            compact('walis', 'tahunAktif', 'filterKampung', 'isSingle')
        );
    }

    /**
     * Export Excel Data Wali Murid Aktif per Kode Kampung beserta Putra-Putri & Ruangannya
     */
    public function exportExcel(Request $request)
    {
        $kampung_id = $request->query('kampung_id');
        $tahunAktif = TahunPelajaran::where('is_active', true)->first();
        $groupedWalis = $this->muridRuanganRepo->getWaliMuridAktifGroupedByKampung($tahunAktif?->id, $kampung_id);
        $filterKampung = $kampung_id ? Kampung::find($kampung_id) : null;

        $namaFileSuffix = $filterKampung ? str_replace(' ', '_', $filterKampung->nama_kampung) : 'Semua_Kampung';
        $filename = "Data_Wali_Murid_Aktif_{$namaFileSuffix}_" . date('Ymd_His') . '.xls';

        $content = view('cetak-baru.export-wali-murid-excel', compact('groupedWalis', 'tahunAktif', 'filterKampung'))->render();

        return response($content, 200, [
            'Content-Type' => 'application/vnd.ms-excel; charset=UTF-8',
            'Content-Disposition' => "attachment; filename=\"{$filename}\"",
            'Pragma' => 'no-cache',
            'Cache-Control' => 'must-revalidate, post-check=0, pre-check=0',
            'Expires' => '0',
        ]);
    }

    /**
     * Modal Buat Akun Satuan / Kelola Akun Aplikasi Wali Murid
     */
    public function modalAkun(Request $request, $id)
    {
        $wali = WaliMurid::with(['kampung', 'user'])->withCount('murids')->findOrFail($id);
        $cleanReg = preg_replace('/[^a-zA-Z0-9._-]/', '', (string) ($wali->no_registrasi ?: $wali->id));
        $suggestedUsername = 'wali_' . strtolower($cleanReg);
        $suggestedEmail = 'wali_' . strtolower($cleanReg) . '@mdthidayatusshibyan.sch.id';
        $redirectTo = $request->query('redirect') === 'show'
            ? route('wali-murid.show', $wali->id)
            : route('wali-murid.index');

        return view('wali-murid.akun-modal', compact('wali', 'suggestedUsername', 'suggestedEmail', 'redirectTo'));
    }

    /**
     * Buat Akun Satuan untuk Wali Murid (role: wali-murid)
     */
    public function createAccount(Request $request, $id)
    {
        $wali = WaliMurid::with('user')->findOrFail($id);

        if ($wali->user_id !== null && $wali->user) {
            $pesan = 'Wali Murid ini sudah memiliki akun login (' . $wali->user->username . ').';
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 422);
            }
            return back()->with('error', $pesan);
        }

        $validated = $request->validate([
            'username' => ['required', 'string', 'min:4', 'max:50', 'alpha_dash', Rule::unique('users', 'username')],
            'email'    => ['required', 'email', 'max:150', Rule::unique('users', 'email')],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ], [
            'username.required'  => 'Username wajib diisi.',
            'username.min'       => 'Username minimal 4 karakter.',
            'username.alpha_dash' => 'Username hanya boleh berisi huruf, angka, strip (-), atau garis bawah (_).',
            'username.unique'    => 'Username ini sudah digunakan oleh akun lain.',
            'email.required'     => 'Email wajib diisi untuk fitur Lupa Kata Sandi (OTP).',
            'email.email'        => 'Format email tidak valid.',
            'email.unique'       => 'Email ini sudah digunakan oleh akun lain.',
            'password.required'  => 'Kata sandi wajib diisi.',
            'password.min'       => 'Kata sandi minimal 6 karakter.',
            'password.confirmed' => 'Konfirmasi kata sandi tidak cocok.',
        ]);

        DB::beginTransaction();
        try {
            $user = User::create([
                'name'      => $wali->nama_kepala_keluarga,
                'username'  => trim($validated['username']),
                'email'     => trim($validated['email']),
                'password'  => Hash::make($validated['password']),
                'is_active' => (bool) $wali->is_active,
            ]);

            $role = Role::firstOrCreate(['name' => 'wali-murid', 'guard_name' => 'web']);
            $user->assignRole($role);

            $wali->update(['user_id' => $user->id]);

            DB::commit();

            $redirectUrl = $request->input('redirect_to') ?: route('wali-murid.index');
            $pesan = "Akun Wali Murid atas nama {$wali->nama_kepala_keluarga} (@{$user->username}) berhasil dibuat!";

            if ($request->wantsJson() || $request->ajax()) {
                return response()->json([
                    'status'   => 'success',
                    'message'  => $pesan,
                    'redirect' => $redirectUrl,
                ]);
            }

            return redirect($redirectUrl)->with('success', $pesan);
        } catch (\Throwable $e) {
            DB::rollBack();
            $pesan = 'Gagal membuat akun Wali Murid: ' . $e->getMessage();
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 500);
            }
            return back()->with('error', $pesan);
        }
    }

    /**
     * Kelola Akun Wali Murid (Edit Username/Email, Toggle Aktif, Reset Password)
     */
    public function updateAccount(Request $request, $id)
    {
        $wali = WaliMurid::with('user')->findOrFail($id);

        if (!$wali->user) {
            $pesan = 'Wali Murid ini belum memiliki akun login.';
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 404);
            }
            return back()->with('error', $pesan);
        }

        $user = $wali->user;

        $validated = $request->validate([
            'username'  => ['required', 'string', 'min:4', 'max:50', 'alpha_dash', Rule::unique('users', 'username')->ignore($user->id)],
            'email'     => ['required', 'email', 'max:150', Rule::unique('users', 'email')->ignore($user->id)],
            'password'  => ['nullable', 'string', 'min:6', 'confirmed'],
            'is_active' => ['nullable', 'boolean'],
        ], [
            'username.required'   => 'Username wajib diisi.',
            'username.min'        => 'Username minimal 4 karakter.',
            'username.alpha_dash' => 'Username hanya boleh berisi huruf, angka, strip (-), atau garis bawah (_).',
            'username.unique'     => 'Username ini sudah digunakan oleh akun lain.',
            'email.required'      => 'Email wajib diisi.',
            'email.email'         => 'Format email tidak valid.',
            'email.unique'        => 'Email ini sudah digunakan oleh akun lain.',
            'password.min'        => 'Kata sandi baru minimal 6 karakter.',
            'password.confirmed'  => 'Konfirmasi kata sandi baru tidak cocok.',
        ]);

        DB::beginTransaction();
        try {
            $isActive = $request->has('is_active') ? (bool) $request->input('is_active') : false;

            $updates = [
                'name'      => $wali->nama_kepala_keluarga,
                'username'  => trim($validated['username']),
                'email'     => trim($validated['email']),
                'is_active' => $isActive,
            ];

            $passwordReset = !empty($validated['password']);
            if ($passwordReset) {
                $updates['password'] = Hash::make($validated['password']);
            }

            $user->update($updates);

            if (!$user->hasRole('wali-murid')) {
                $role = Role::firstOrCreate(['name' => 'wali-murid', 'guard_name' => 'web']);
                $user->assignRole($role);
            }

            // Revoke seluruh sesi token aktif jika kata sandi direset atau akun dinonaktifkan
            if ($passwordReset || !$isActive) {
                $user->tokens()->delete();
            }

            DB::commit();

            $redirectUrl = $request->input('redirect_to') ?: route('wali-murid.index');
            $pesan = $passwordReset
                ? "Akun & kata sandi baru untuk {$wali->nama_kepala_keluarga} (@{$user->username}) berhasil diperbarui!"
                : "Akun login untuk {$wali->nama_kepala_keluarga} (@{$user->username}) berhasil diperbarui!";

            if ($request->wantsJson() || $request->ajax()) {
                return response()->json([
                    'status'   => 'success',
                    'message'  => $pesan,
                    'redirect' => $redirectUrl,
                ]);
            }

            return redirect($redirectUrl)->with('success', $pesan);
        } catch (\Throwable $e) {
            DB::rollBack();
            $pesan = 'Gagal memperbarui akun Wali Murid: ' . $e->getMessage();
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 500);
            }
            return back()->with('error', $pesan);
        }
    }

    /**
     * Modal Generate Akun Massal Wali Murid
     */
    public function modalBulkGenerateAkun(Request $request)
    {
        $kampungs = Kampung::orderBy('kode', 'asc')->get();
        $selectedKampungId = $request->query('kampung_id');

        $totalTanpaAkun = WaliMurid::where('is_active', true)
            ->whereNull('user_id')
            ->when($selectedKampungId, fn($q) => $q->where('kampung_id', $selectedKampungId))
            ->count();

        return view('wali-murid.bulk-akun-modal', compact('kampungs', 'selectedKampungId', 'totalTanpaAkun'));
    }

    /**
     * Proses Generate Akun Massal bagi Wali Murid Aktif yang belum memiliki akun
     */
    public function bulkGenerateAccount(Request $request)
    {
        $validated = $request->validate([
            'kampung_id'       => ['nullable', 'exists:kampungs,id'],
            'password_mode'    => ['required', Rule::in(['no_registrasi', 'custom', 'random'])],
            'default_password' => ['required_if:password_mode,custom', 'nullable', 'string', 'min:6'],
        ], [
            'password_mode.required'       => 'Pilih metode kata sandi awal.',
            'default_password.required_if' => 'Kata sandi bawaan wajib diisi jika memilih mode kata sandi kustom.',
            'default_password.min'         => 'Kata sandi bawaan minimal 6 karakter.',
        ]);

        $walis = WaliMurid::with('kampung')
            ->where('is_active', true)
            ->whereNull('user_id')
            ->when($validated['kampung_id'] ?? null, fn($q, $kpId) => $q->where('kampung_id', $kpId))
            ->orderBy('no_registrasi', 'asc')
            ->get();

        if ($walis->isEmpty()) {
            $pesan = 'Seluruh Wali Murid aktif pada filter terpilih sudah memiliki akun login.';
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 422);
            }
            return back()->with('warning', $pesan);
        }

        $generatedRows = [];

        DB::beginTransaction();
        try {
            $role = Role::firstOrCreate(['name' => 'wali-murid', 'guard_name' => 'web']);

            foreach ($walis as $wali) {
                $cleanReg = preg_replace('/[^a-zA-Z0-9._-]/', '', (string) ($wali->no_registrasi ?: $wali->id));
                $baseUsername = 'wali_' . strtolower($cleanReg);
                $username = $baseUsername;
                $suffix = 1;
                while (User::where('username', $username)->exists()) {
                    $username = $baseUsername . '_' . $suffix;
                    $suffix++;
                }

                $baseEmail = $username . '@mdthidayatusshibyan.sch.id';
                $email = $baseEmail;
                $emailSuffix = 1;
                while (User::where('email', $email)->exists()) {
                    $email = $username . '_' . $emailSuffix . '@mdthidayatusshibyan.sch.id';
                    $emailSuffix++;
                }

                $plainPassword = match ($validated['password_mode']) {
                    'custom'        => (string) $validated['default_password'],
                    'random'        => Str::lower(Str::random(8)),
                    'no_registrasi' => strlen((string) $wali->no_registrasi) >= 6
                        ? (string) $wali->no_registrasi
                        : 'wali' . $wali->no_registrasi,
                };

                $user = User::create([
                    'name'      => $wali->nama_kepala_keluarga,
                    'username'  => $username,
                    'email'     => $email,
                    'password'  => Hash::make($plainPassword),
                    'is_active' => true,
                ]);
                $user->assignRole($role);

                $wali->update(['user_id' => $user->id]);

                $generatedRows[] = [
                    'no_registrasi'        => $wali->no_registrasi,
                    'nama_kepala_keluarga' => $wali->nama_kepala_keluarga,
                    'kampung'              => $wali->kampung->nama_kampung ?? '-',
                    'username'             => $username,
                    'email'                => $email,
                    'password_awal'        => $plainPassword,
                ];
            }

            DB::commit();

            // Simpan hasil kredensial sementara di sesi untuk diunduh sebagai CSV
            session()->put('last_generated_wali_accounts', $generatedRows);

            $count = count($generatedRows);
            $pesan = "Berhasil membuat {$count} akun Wali Murid secara massal! Anda dapat mengunduh daftar kredensial CSV melalui banner notifikasi.";

            $redirectUrl = route('wali-murid.index', array_filter([
                'kampung_id' => $validated['kampung_id'] ?? null,
            ]));

            if ($request->wantsJson() || $request->ajax()) {
                return response()->json([
                    'status'   => 'success',
                    'message'  => $pesan,
                    'redirect' => $redirectUrl,
                ]);
            }

            return redirect($redirectUrl)->with('success', $pesan);
        } catch (\Throwable $e) {
            DB::rollBack();
            $pesan = 'Gagal generate akun massal: ' . $e->getMessage();
            if ($request->wantsJson() || $request->ajax()) {
                return response()->json(['status' => 'error', 'message' => $pesan], 500);
            }
            return back()->with('error', $pesan);
        }
    }

    /**
     * Unduh CSV daftar kredensial hasil Generate Akun Massal terakhir di sesi ini
     */
    public function exportGeneratedAccounts()
    {
        $rows = session()->get('last_generated_wali_accounts', []);

        if (empty($rows)) {
            return redirect()->route('wali-murid.index')
                ->with('warning', 'Tidak ada data kredensial generate massal terbaru untuk diunduh.');
        }

        $filename = 'Kredensial_Akun_Wali_Murid_' . date('Ymd_His') . '.csv';
        $headers = [
            'Content-Type'        => 'text/csv; charset=UTF-8',
            'Content-Disposition' => "attachment; filename=\"{$filename}\"",
            'Pragma'              => 'no-cache',
            'Cache-Control'       => 'must-revalidate, post-check=0, pre-check=0',
            'Expires'             => '0',
        ];

        $callback = function () use ($rows) {
            $file = fopen('php://output', 'w');
            // UTF-8 BOM agar rapi dibuka di Excel
            fwrite($file, "\xEF\xBB\xBF");
            fputcsv($file, ['No. Registrasi', 'Nama Kepala Keluarga', 'Kampung', 'Username Login', 'Email Login', 'Kata Sandi Awal']);
            foreach ($rows as $row) {
                fputcsv($file, [
                    $row['no_registrasi'],
                    $row['nama_kepala_keluarga'],
                    $row['kampung'],
                    $row['username'],
                    $row['email'],
                    $row['password_awal'],
                ]);
            }
            fclose($file);
        };

        return response()->stream($callback, 200, $headers);
    }
}
