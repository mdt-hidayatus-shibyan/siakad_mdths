<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Role;
use App\Models\User;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (!Schema::hasColumn('wali_murids', 'user_id')) {
            Schema::table('wali_murids', function (Blueprint $table) {
                $table->foreignId('user_id')
                    ->nullable()
                    ->unique()
                    ->after('id')
                    ->constrained('users')
                    ->nullOnDelete();
            });
        }

        // Backfill akun lama: tautkan users dengan username 'wali_<no_registrasi>' ke wali_murids.user_id
        $walis = DB::table('wali_murids')
            ->select('id', 'no_registrasi', 'nama_kepala_keluarga')
            ->whereNull('user_id')
            ->get();

        $waliRole = null;
        if (Schema::hasTable('roles')) {
            $waliRole = Role::firstOrCreate([
                'name' => 'wali-murid',
                'guard_name' => 'web',
            ]);
        }

        foreach ($walis as $wali) {
            if (empty($wali->no_registrasi)) {
                continue;
            }

            $legacyUsername = 'wali_' . $wali->no_registrasi;
            $user = User::where('username', $legacyUsername)->first();

            if (!$user) {
                continue;
            }

            // Hindari benturan unique user_id jika sudah terhubung ke wali lain
            $alreadyLinked = DB::table('wali_murids')
                ->where('user_id', $user->id)
                ->exists();

            if ($alreadyLinked) {
                continue;
            }

            DB::table('wali_murids')
                ->where('id', $wali->id)
                ->update(['user_id' => $user->id]);

            if ($waliRole && !$user->hasRole('wali-murid')) {
                $user->assignRole($waliRole);
            }
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasColumn('wali_murids', 'user_id')) {
            Schema::table('wali_murids', function (Blueprint $table) {
                $table->dropForeign(['user_id']);
                $table->dropUnique(['user_id']);
                $table->dropColumn('user_id');
            });
        }
    }
};
