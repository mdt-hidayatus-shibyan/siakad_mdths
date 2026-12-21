<?php

namespace App\Http\Controllers\MasterData;

use App\Http\Controllers\Controller;
use App\Models\Murid;
use App\Models\Ruangan;
use App\Models\SekretarisRuangan;
use App\Models\TahunPelajaran;
use App\Models\User;
use App\Repositories\MuridRuanganRepository;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Spatie\Permission\Models\Role;

class SekretarisRuanganController extends Controller
{
    protected MuridRuanganRepository $muridRuanganRepo;

    public function __construct(MuridRuanganRepository $muridRuanganRepo)
    {
        $this->muridRuanganRepo = $muridRuanganRepo;
    }

    public function index(Request $request)
    {
        $search = trim((string) $request->input('search', ''));
        $filterTp = $request->input('tahun_pelajaran_id');

        if (!$filterTp) {
            $activeTp = TahunPelajaran::where('is_active', true)->first();
            $filterTp = $activeTp?->id ?? TahunPelajaran::orderBy('id', 'desc')->value('id');
        }

        $ruangans = Ruangan::with([
            'level.tingkat',
            'waliRuangan',
            'sekretarisRuangan' => fn($q) => $q->where('tahun_pelajaran_id', $filterTp)->with(['murid', 'user']),
            'sekretarisRuangans' => fn($q) => $q->where('tahun_pelajaran_id', $filterTp)->with(['murid', 'user']),
        ])
            ->when($filterTp, fn($q) => $q->where('tahun_pelajaran_id', $filterTp))
            ->when($search !== '', function ($q) use ($search) {
                $q->where(function ($sub) use ($search) {
                    $sub->where('nama_ruangan', 'like', "%{$search}%")
                        ->orWhereHas('waliRuangan', fn($w) => $w->where('nama_lengkap', 'like', "%{$search}%"))
                        ->orWhereHas('sekretarisRuangans.murid', function ($m) use ($search) {
                            $m->where('nama_lengkap', 'like', "%{$search}%")
                                ->orWhere('nism', 'like', "%{$search}%");
                        })
                        ->orWhereHas('sekretarisRuangans.user', function ($u) use ($search) {
                            $u->where('username', 'like', "%{$search}%")
                                ->orWhere('email', 'like', "%{$search}%");
                        });
                });
            })
            ->berdasarkanHakAkses()
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get();

        $tahunPelajarans = TahunPelajaran::orderBy('is_active', 'desc')->orderBy('id', 'desc')->get();

        return view('sekretaris-ruangan.index', compact('ruangans', 'tahunPelajarans', 'filterTp'));
    }

    public function create(Request $request)
    {
        $tahunPelajarans = TahunPelajaran::orderBy('is_active', 'desc')->orderBy('id', 'desc')->get();
        $selectedTpId = (int) ($request->input('tahun_pelajaran_id') ?: ($tahunPelajarans->firstWhere('is_active', true)?->id ?? $tahunPelajarans->first()?->id));
        $selectedRuanganId = $request->filled('ruangan_id') ? (int) $request->ruangan_id : null;

        $assignedRuanganIds = SekretarisRuangan::where('tahun_pelajaran_id', $selectedTpId)
            ->pluck('ruangan_id')
            ->toArray();

        $ruangans = Ruangan::with(['level.tingkat', 'waliRuangan'])
            ->where('tahun_pelajaran_id', $selectedTpId)
            ->whereNotIn('id', $assignedRuanganIds)
            ->berdasarkanHakAkses()
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get();

        if ($selectedRuanganId && !$ruangans->contains('id', $selectedRuanganId)) {
            $selectedRuanganId = $ruangans->first()?->id;
        } elseif (!$selectedRuanganId) {
            $selectedRuanganId = $ruangans->first()?->id;
        }

        $murids = collect();
        if ($selectedRuanganId && $selectedTpId) {
            $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($selectedRuanganId, $selectedTpId);
        }

        return view('sekretaris-ruangan.create', compact(
            'tahunPelajarans',
            'selectedTpId',
            'ruangans',
            'selectedRuanganId',
            'murids'
        ));
    }

    public function muridByRuangan(Request $request)
    {
        $tahunId = (int) $request->input('tahun_pelajaran_id');
        $ruanganId = (int) $request->input('ruangan_id');

        if (!$tahunId || !$ruanganId) {
            return response()->json(['murids' => [], 'ruangans' => []]);
        }

        $ruangan = Ruangan::find($ruanganId);
        if (!$ruangan) {
            return response()->json(['murids' => [], 'ruangans' => []]);
        }

        $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun($ruanganId, $tahunId);
        $assignedMuridIds = SekretarisRuangan::where('tahun_pelajaran_id', $tahunId)
            ->when($request->filled('exclude_id'), fn($q) => $q->where('id', '!=', (int) $request->exclude_id))
            ->pluck('murid_id')
            ->flip()
            ->toArray();

        $previousAccounts = SekretarisRuangan::with('user')
            ->whereIn('murid_id', $murids->pluck('id'))
            ->latest('id')
            ->get()
            ->keyBy('murid_id');

        $dataMurid = $murids->map(function ($m) use ($assignedMuridIds, $previousAccounts) {
            $prevUser = $previousAccounts->get($m->id)?->user;
            $nismClean = preg_replace('/[^a-zA-Z0-9._-]/', '', (string) ($m->nism ?: $m->id));
            return [
                'id' => $m->id,
                'nama_lengkap' => $m->nama_lengkap,
                'nism' => $m->nism ?? '-',
                'jenis_kelamin' => $m->jenis_kelamin ?? 'L',
                'sudah_ditugaskan' => isset($assignedMuridIds[$m->id]),
                'existing_username' => $prevUser?->username,
                'existing_email' => $prevUser?->email,
                'existing_no_hp' => $previousAccounts->get($m->id)?->no_hp,
                'suggested_username' => $prevUser?->username ?? ('sek_' . strtolower($nismClean)),
                'suggested_email' => $prevUser?->email ?? ('sek_' . strtolower($nismClean) . '@mdths.sch.id'),
                'suggested_no_hp' => $previousAccounts->get($m->id)?->no_hp ?? '',
            ];
        })->values();

        return response()->json(['murids' => $dataMurid]);
    }

    public function ruanganByTahun(Request $request)
    {
        $tahunId = (int) $request->input('tahun_pelajaran_id');
        if (!$tahunId) {
            return response()->json(['ruangans' => []]);
        }

        $assignedRuanganIds = SekretarisRuangan::where('tahun_pelajaran_id', $tahunId)
            ->pluck('ruangan_id')
            ->toArray();

        $ruangans = Ruangan::with(['level', 'waliRuangan'])
            ->where('tahun_pelajaran_id', $tahunId)
            ->whereNotIn('id', $assignedRuanganIds)
            ->berdasarkanHakAkses()
            ->orderBy('level_id', 'asc')
            ->orderBy('nama_ruangan', 'asc')
            ->get()
            ->map(fn($r) => [
                'id' => $r->id,
                'nama_ruangan' => $r->nama_ruangan,
                'nama_level' => $r->level?->nama_level ?? '-',
                'wali_nama' => $r->waliRuangan?->nama_lengkap ?? 'Belum ada wali',
            ]);

        return response()->json(['ruangans' => $ruangans]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'tahun_pelajaran_id' => 'required|exists:tahun_pelajarans,id',
            'ruangan_id'         => 'required|exists:ruangans,id',
            'murid_id'           => 'required|exists:murids,id',
            'username'           => 'required|string|max:100',
            'email'              => 'required|email|max:150',
            'no_hp'              => 'nullable|string|max:25',
            'password'           => 'nullable|string|min:6',
            'keterangan'         => 'nullable|string|max:500',
        ]);

        $tahunId = (int) $request->tahun_pelajaran_id;
        $ruanganId = (int) $request->ruangan_id;
        $muridId = (int) $request->murid_id;

        $ruangan = Ruangan::findOrFail($ruanganId);
        if ((int) $ruangan->tahun_pelajaran_id !== $tahunId) {
            return response()->json([
                'status' => 'error',
                'message' => 'Ruangan tidak sesuai dengan Tahun Pelajaran yang dipilih.',
            ], 422);
        }

        $muridAnggota = $this->muridRuanganRepo
            ->getMuridAktifByRuanganAndTahun($ruanganId, $tahunId)
            ->firstWhere('id', $muridId);

        if (!$muridAnggota) {
            return response()->json([
                'status' => 'error',
                'message' => 'Sekretaris Ruangan wajib dipilih dari Murid aktif anggota ruangan tersebut.',
            ], 422);
        }

        if (SekretarisRuangan::where('tahun_pelajaran_id', $tahunId)->where('ruangan_id', $ruanganId)->exists()) {
            return response()->json([
                'status' => 'error',
                'message' => 'Ruangan ini sudah memiliki Sekretaris Ruangan pada Tahun Pelajaran terpilih.',
            ], 422);
        }

        if (SekretarisRuangan::where('tahun_pelajaran_id', $tahunId)->where('murid_id', $muridId)->exists()) {
            return response()->json([
                'status' => 'error',
                'message' => 'Murid ini sudah menjadi Sekretaris di ruangan lain pada Tahun Pelajaran terpilih.',
            ], 422);
        }

        $existingAssignment = SekretarisRuangan::with('user')
            ->where('murid_id', $muridId)
            ->latest('id')
            ->first();
        $reusedUser = $existingAssignment?->user;

        $username = trim((string) $request->username);
        $email = trim((string) $request->email);

        $request->validate([
            'username' => [
                'required',
                'string',
                'max:100',
                Rule::unique('users', 'username')->ignore($reusedUser?->id),
            ],
            'email' => [
                'required',
                'email',
                'max:150',
                Rule::unique('users', 'email')->ignore($reusedUser?->id),
            ],
        ]);

        if (!$reusedUser && !$request->filled('password')) {
            return response()->json([
                'status' => 'error',
                'message' => 'Kata sandi wajib diisi untuk membuat akun login Sekretaris baru.',
            ], 422);
        }

        DB::beginTransaction();
        try {
            Role::firstOrCreate(['name' => 'sekretaris', 'guard_name' => 'web']);

            if ($reusedUser) {
                $userData = [
                    'name' => $muridAnggota->nama_lengkap,
                    'username' => $username,
                    'email' => $email,
                    'is_active' => true,
                ];
                if ($request->filled('password')) {
                    $userData['password'] = Hash::make($request->password);
                }
                $reusedUser->update($userData);
                $user = $reusedUser;
            } else {
                $user = User::create([
                    'name' => $muridAnggota->nama_lengkap,
                    'username' => $username,
                    'email' => $email,
                    'password' => Hash::make($request->password),
                    'is_active' => true,
                ]);
            }

            if (!$user->hasRole('sekretaris')) {
                $user->assignRole('sekretaris');
            }

            SekretarisRuangan::create([
                'tahun_pelajaran_id' => $tahunId,
                'ruangan_id' => $ruanganId,
                'murid_id' => $muridId,
                'user_id' => $user->id,
                'no_hp' => $request->filled('no_hp') ? trim((string) $request->no_hp) : null,
                'keterangan' => $request->keterangan,
                'is_active' => true,
                'created_by' => Auth::id(),
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => "Sekretaris Ruangan {$ruangan->nama_ruangan} berhasil ditetapkan atas nama {$muridAnggota->nama_lengkap}!",
                'redirect' => route('sekretaris-ruangan.index', ['tahun_pelajaran_id' => $tahunId]),
            ]);
        } catch (\Throwable $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Gagal menyimpan Sekretaris Ruangan: ' . $e->getMessage(),
            ], 500);
        }
    }

    public function edit(Request $request, $id)
    {
        $sekretaris = SekretarisRuangan::with(['tahunPelajaran', 'ruangan.level', 'ruangan.waliRuangan', 'murid', 'user'])
            ->findOrFail($id);

        $murids = $this->muridRuanganRepo->getMuridAktifByRuanganAndTahun(
            $sekretaris->ruangan_id,
            $sekretaris->tahun_pelajaran_id
        );

        return view('sekretaris-ruangan.edit', compact('sekretaris', 'murids'));
    }

    public function update(Request $request, $id)
    {
        $sekretaris = SekretarisRuangan::with(['ruangan', 'user'])->findOrFail($id);

        $request->validate([
            'murid_id'   => 'required|exists:murids,id',
            'username'   => ['required', 'string', 'max:100', Rule::unique('users', 'username')->ignore($sekretaris->user_id)],
            'email'      => ['required', 'email', 'max:150', Rule::unique('users', 'email')->ignore($sekretaris->user_id)],
            'no_hp'      => 'nullable|string|max:25',
            'password'   => 'nullable|string|min:6',
            'keterangan' => 'nullable|string|max:500',
            'is_active'  => 'nullable|boolean',
        ]);

        $newMuridId = (int) $request->murid_id;
        $muridAnggota = $this->muridRuanganRepo
            ->getMuridAktifByRuanganAndTahun($sekretaris->ruangan_id, $sekretaris->tahun_pelajaran_id)
            ->firstWhere('id', $newMuridId);

        if (!$muridAnggota) {
            return response()->json([
                'status' => 'error',
                'message' => 'Sekretaris Ruangan wajib dipilih dari Murid aktif anggota ruangan tersebut.',
            ], 422);
        }

        if (SekretarisRuangan::where('tahun_pelajaran_id', $sekretaris->tahun_pelajaran_id)
            ->where('murid_id', $newMuridId)
            ->where('id', '!=', $sekretaris->id)
            ->exists()
        ) {
            return response()->json([
                'status' => 'error',
                'message' => 'Murid tersebut sudah ditugaskan sebagai Sekretaris di ruangan lain pada tahun ini.',
            ], 422);
        }

        DB::beginTransaction();
        try {
            $isActive = $request->has('is_active') ? $request->boolean('is_active') : $sekretaris->is_active;

            $userData = [
                'name' => $muridAnggota->nama_lengkap,
                'username' => trim((string) $request->username),
                'email' => trim((string) $request->email),
                'is_active' => $isActive,
            ];
            if ($request->filled('password')) {
                $userData['password'] = Hash::make($request->password);
            }
            $sekretaris->user->update($userData);

            $sekretaris->update([
                'murid_id' => $newMuridId,
                'no_hp' => $request->filled('no_hp') ? trim((string) $request->no_hp) : null,
                'keterangan' => $request->keterangan,
                'is_active' => $isActive,
            ]);

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Data Sekretaris Ruangan berhasil diperbarui!',
                'redirect' => route('sekretaris-ruangan.index', ['tahun_pelajaran_id' => $sekretaris->tahun_pelajaran_id]),
            ]);
        } catch (\Throwable $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Gagal memperbarui Sekretaris Ruangan: ' . $e->getMessage(),
            ], 500);
        }
    }

    public function toggleStatus(Request $request, $id)
    {
        try {
            $request->validate(['is_active' => 'required|boolean']);

            $sekretaris = SekretarisRuangan::with('user')->findOrFail($id);
            $newStatus = $request->boolean('is_active');
            $sekretaris->update(['is_active' => $newStatus]);

            if ($sekretaris->user) {
                $sekretaris->user->update(['is_active' => $newStatus]);
            }

            return response()->json([
                'status' => 'success',
                'message' => 'Status Sekretaris Ruangan berhasil diperbarui!',
                'reload' => false,
            ], 200);
        } catch (\Throwable $e) {
            return response()->json([
                'status' => 'error',
                'message' => 'Gagal memperbarui status: ' . $e->getMessage(),
            ], 500);
        }
    }

    public function destroy($id)
    {
        DB::beginTransaction();
        try {
            $sekretaris = SekretarisRuangan::with('user')->findOrFail($id);
            $user = $sekretaris->user;
            $sekretaris->delete();

            // Jika user tidak lagi memiliki penugasan sekretaris lain, nonaktifkan akun (jaga jejak audit historis)
            if ($user && !$user->sekretarisRuangans()->where('is_active', true)->exists()) {
                $user->update(['is_active' => false]);
            }

            DB::commit();

            return response()->json([
                'status' => 'success',
                'message' => 'Penugasan Sekretaris Ruangan berhasil dihapus!',
            ], 200);
        } catch (\Throwable $e) {
            DB::rollBack();
            return response()->json([
                'status' => 'error',
                'message' => 'Gagal menghapus data: ' . $e->getMessage(),
            ], 500);
        }
    }
}
