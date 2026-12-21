<?php

namespace Database\Seeders;

use App\Models\KonfigurasiMenu\Menu;
use App\Models\KonfigurasiMenu\Permission;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Cache;
use Spatie\Permission\Models\Role;
use Spatie\Permission\PermissionRegistrar;

class IncrementalRbacSeeder extends Seeder
{
    /**
     * Menambahkan role, menu, dan permission baru secara idempoten
     * tanpa melakukan truncate menu maupun reset (syncPermissions) role existing.
     */
    public function run(): void
    {
        app()[PermissionRegistrar::class]->forgetCachedPermissions();

        $createdRoles = 0;
        $createdMenus = 0;
        $createdPermissions = 0;

        // 1. Tambahkan role yang belum ada tanpa menyentuh permission role existing
        foreach (RbacSeeder::defaultRoles() as $roleName => $roleDesc) {
            $role = Role::firstOrCreate([
                'name'       => $roleName,
                'guard_name' => 'web',
            ]);
            if ($role->wasRecentlyCreated) {
                $createdRoles++;
            }
        }

        $adminRole = Role::where('name', 'administrator')
            ->where('guard_name', 'web')
            ->first();

        // 2. Tambahkan menu, submenu, dan permission baru saja
        foreach (RbacSeeder::menuTree() as $mItem) {
            $mainMenu = Menu::firstOrCreate(
                ['url' => $mItem['url']],
                [
                    'name'         => $mItem['name'],
                    'category'     => $mItem['category'],
                    'icon'         => $mItem['icon'] ?? 'bi-circle',
                    'orders'       => $mItem['orders'] ?? 1,
                    'is_active'    => 1,
                    'main_menu_id' => null,
                ]
            );
            if ($mainMenu->wasRecentlyCreated) {
                $createdMenus++;
            }

            $this->syncMissingMenuPermissions(
                $mainMenu,
                $mItem['url'],
                $mItem['permissions'] ?? [],
                $adminRole,
                $createdPermissions
            );

            foreach ($mItem['sub_menus'] ?? [] as $subItem) {
                $subMenu = Menu::firstOrCreate(
                    ['url' => $subItem['url']],
                    [
                        'name'         => $subItem['name'],
                        'category'     => $mItem['category'],
                        'icon'         => $subItem['icon'] ?? 'bi-circle',
                        'orders'       => $subItem['orders'] ?? 1,
                        'is_active'    => 1,
                        'main_menu_id' => $mainMenu->id,
                    ]
                );
                if ($subMenu->wasRecentlyCreated) {
                    $createdMenus++;
                }

                $this->syncMissingMenuPermissions(
                    $subMenu,
                    $subItem['url'],
                    $subItem['permissions'] ?? [],
                    $adminRole,
                    $createdPermissions
                );
            }
        }

        // 3. Bersihkan cache Spatie & navigasi menu
        app()[PermissionRegistrar::class]->forgetCachedPermissions();
        Cache::forget('menus');
        Cache::forget('urlMenu');
        Cache::forget('menus_hierarchy_with_permissions');

        $this->command?->info(
            "IncrementalRbacSeeder selesai: +{$createdRoles} role, +{$createdMenus} menu, +{$createdPermissions} permission (permission existing tetap aman)."
        );
    }

    private function syncMissingMenuPermissions(
        Menu $menu,
        string $url,
        array $actions,
        ?Role $adminRole,
        int &$createdPermissions
    ): void {
        if (empty($actions)) {
            return;
        }

        $identifier = ($url === '#' || str_starts_with($url, '#'))
            ? strtolower(str_replace('#', '', $url))
            : $url;

        $permIds = [];
        foreach ($actions as $action) {
            $permName = strtolower(trim($action . ' ' . $identifier));
            $perm = Permission::firstOrCreate([
                'name'       => $permName,
                'guard_name' => 'web',
            ]);
            if ($perm->wasRecentlyCreated) {
                $createdPermissions++;
                $adminRole?->givePermissionTo($perm);
            }
            $permIds[] = $perm->id;
        }

        $menu->permissions()->syncWithoutDetaching($permIds);
    }
}
