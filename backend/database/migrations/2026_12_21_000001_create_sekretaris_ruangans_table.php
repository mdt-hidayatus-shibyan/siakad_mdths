<?php

use App\Models\KonfigurasiMenu\Menu;
use App\Models\KonfigurasiMenu\Permission;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Role;
use Spatie\Permission\PermissionRegistrar;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('sekretaris_ruangans')) {
            Schema::create('sekretaris_ruangans', function (Blueprint $table) {
                $table->id();
                $table->foreignId('tahun_pelajaran_id')->constrained('tahun_pelajarans')->cascadeOnDelete();
                $table->foreignId('ruangan_id')->constrained('ruangans')->cascadeOnDelete();
                $table->foreignId('murid_id')->constrained('murids')->cascadeOnDelete();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->text('keterangan')->nullable();
                $table->boolean('is_active')->default(true);
                $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
                $table->timestamps();

                $table->unique(['tahun_pelajaran_id', 'ruangan_id'], 'uq_sekretaris_tp_ruangan');
                $table->unique(['tahun_pelajaran_id', 'murid_id'], 'uq_sekretaris_tp_murid');
                $table->unique(['tahun_pelajaran_id', 'user_id'], 'uq_sekretaris_tp_user');
            });
        }

        // Pastikan role Spatie 'sekretaris' tersedia
        app()[PermissionRegistrar::class]->forgetCachedPermissions();
        Role::firstOrCreate(['name' => 'sekretaris', 'guard_name' => 'web']);

        // Daftarkan menu 'Sekretaris Ruangan' di bawah Master Data bila tabel menu tersedia
        if (Schema::hasTable('menus') && Schema::hasTable('permissions')) {
            $masterParent = Menu::where('url', '#master-data')->first();
            if ($masterParent) {
                $menu = Menu::firstOrCreate(
                    ['url' => 'sekretaris-ruangan.index'],
                    [
                        'name'         => 'Sekretaris Ruangan',
                        'category'     => $masterParent->category ?? 'MASTER DATA',
                        'icon'         => 'bi-person-check-fill',
                        'orders'       => 9,
                        'is_active'    => 1,
                        'main_menu_id' => $masterParent->id,
                    ]
                );

                $permIds = [];
                $permModels = [];
                foreach (['read', 'create', 'update', 'delete'] as $action) {
                    $perm = Permission::firstOrCreate([
                        'name'       => "{$action} sekretaris-ruangan.index",
                        'guard_name' => 'web',
                    ]);
                    $permIds[] = $perm->id;
                    $permModels[] = $perm;
                }
                $menu->permissions()->syncWithoutDetaching($permIds);

                foreach (['administrator', 'staff'] as $roleName) {
                    $role = Role::where('name', $roleName)->where('guard_name', 'web')->first();
                    if ($role) {
                        $role->givePermissionTo($permModels);
                    }
                }
            }
        }
    }

    public function down(): void
    {
        if (Schema::hasTable('menus')) {
            $menu = Menu::where('url', 'sekretaris-ruangan.index')->first();
            if ($menu) {
                $menu->permissions()->detach();
                $menu->delete();
            }
        }

        Schema::dropIfExists('sekretaris_ruangans');
    }
};
