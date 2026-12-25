<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\PermissionRegistrar;

return new class extends Migration
{
    public function up(): void
    {
        $now = now();

        $parentMenu = DB::table('menus')
            ->where('url', '#panitia-ikhtibar')
            ->first();

        if (!$parentMenu) {
            return;
        }

        $menu = DB::table('menus')
            ->where('url', 'evaluasi-ikhtibar.index')
            ->first();

        if (!$menu) {
            $maxOrder = (int) DB::table('menus')
                ->where('main_menu_id', $parentMenu->id)
                ->max('orders');

            $menuId = DB::table('menus')->insertGetId([
                'name'         => 'Evaluasi Ikhtibar',
                'url'          => 'evaluasi-ikhtibar.index',
                'category'     => $parentMenu->category ?? 'KEPANITIAAN',
                'icon'         => 'bi-clipboard2-check',
                'is_active'    => 1,
                'orders'       => $maxOrder + 1,
                'main_menu_id' => $parentMenu->id,
                'created_at'   => $now,
                'updated_at'   => $now,
            ]);
        } else {
            $menuId = $menu->id;
        }

        $permNames = [
            'read evaluasi-ikhtibar.index',
            'create evaluasi-ikhtibar.index',
            'update evaluasi-ikhtibar.index',
            'delete evaluasi-ikhtibar.index',
        ];

        // Cari role yang sudah memiliki izin spj-ikhtibar (termasuk administrator)
        $targetRoleIds = DB::table('role_has_permissions as rhp')
            ->join('permissions as p', 'p.id', '=', 'rhp.permission_id')
            ->where('p.name', 'read spj-ikhtibar.index')
            ->pluck('rhp.role_id')
            ->toArray();

        $adminRoleId = DB::table('roles')->where('name', 'administrator')->value('id');
        if ($adminRoleId && !in_array($adminRoleId, $targetRoleIds, true)) {
            $targetRoleIds[] = $adminRoleId;
        }

        foreach ($permNames as $permName) {
            $perm = DB::table('permissions')
                ->where('name', $permName)
                ->where('guard_name', 'web')
                ->first();

            if (!$perm) {
                $permId = DB::table('permissions')->insertGetId([
                    'name'       => $permName,
                    'guard_name' => 'web',
                    'created_at' => $now,
                    'updated_at' => $now,
                ]);
            } else {
                $permId = $perm->id;
            }

            $existsMenuPerm = DB::table('menu_permission')
                ->where('menu_id', $menuId)
                ->where('permission_id', $permId)
                ->exists();

            if (!$existsMenuPerm) {
                DB::table('menu_permission')->insert([
                    'menu_id'       => $menuId,
                    'permission_id' => $permId,
                ]);
            }

            foreach ($targetRoleIds as $roleId) {
                $existsRolePerm = DB::table('role_has_permissions')
                    ->where('permission_id', $permId)
                    ->where('role_id', $roleId)
                    ->exists();

                if (!$existsRolePerm) {
                    DB::table('role_has_permissions')->insert([
                        'permission_id' => $permId,
                        'role_id'       => $roleId,
                    ]);
                }
            }
        }

        if (class_exists(PermissionRegistrar::class)) {
            app(PermissionRegistrar::class)->forgetCachedPermissions();
        }
        Cache::forget('menus');
        Cache::forget('urlMenu');
        Cache::forget('menus_hierarchy_with_permissions');
    }

    public function down(): void
    {
        $menu = DB::table('menus')->where('url', 'evaluasi-ikhtibar.index')->first();
        $permNames = [
            'read evaluasi-ikhtibar.index',
            'create evaluasi-ikhtibar.index',
            'update evaluasi-ikhtibar.index',
            'delete evaluasi-ikhtibar.index',
        ];

        $permIds = DB::table('permissions')
            ->whereIn('name', $permNames)
            ->pluck('id')
            ->toArray();

        if (!empty($permIds)) {
            DB::table('role_has_permissions')->whereIn('permission_id', $permIds)->delete();
            DB::table('menu_permission')->whereIn('permission_id', $permIds)->delete();
            DB::table('permissions')->whereIn('id', $permIds)->delete();
        }

        if ($menu) {
            DB::table('menu_permission')->where('menu_id', $menu->id)->delete();
            DB::table('menus')->where('id', $menu->id)->delete();
        }

        if (class_exists(PermissionRegistrar::class)) {
            app(PermissionRegistrar::class)->forgetCachedPermissions();
        }
        Cache::forget('menus');
        Cache::forget('urlMenu');
        Cache::forget('menus_hierarchy_with_permissions');
    }
};
