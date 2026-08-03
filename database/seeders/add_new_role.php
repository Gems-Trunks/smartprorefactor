<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class add_new_role extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        DB::table('roles')->insertOrIgnore(
            ['guard_name' => 'web', 'name' => 'non_staff', 'created_at' => now(), 'updated_at' => now()],
        );
    }
}
