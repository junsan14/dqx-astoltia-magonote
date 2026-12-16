<?php

namespace Tests\Feature;

use App\Models\User;
use Tests\TestCase;

class EditorAccessTest extends TestCase
{
    public function test_registration_does_not_grant_admin(): void
    {
        (require database_path('migrations/0001_01_01_000000_create_users_table.php'))->up();
        (require database_path('migrations/2026_03_18_130243_add_is_admin_to_users_table.php'))->up();
        $data = ['name'=>'Test','email'=>'member@example.org','password'=>'Example!1234','password_confirmation'=>'Example!1234','is_admin'=>true];
        $this->postJson('/register', $data)->assertNoContent();
        $this->assertFalse((bool) User::firstOrFail()->is_admin);
        $this->postJson('/logout')->assertNoContent();
        $this->postJson('/login', $data)->assertNoContent();
        $this->getJson('/api/user')->assertOk();
        $this->postJson('/api/crystal-rules', [])->assertForbidden();
    }

    public function test_editor_routes_require_admin(): void
    {
        $this->postJson('/api/crystal-rules', [])->assertUnauthorized();
        $this->actingAs((new User)->forceFill(['id'=>1,'is_admin'=>false]));
        $this->postJson('/api/crystal-rules', [])->assertForbidden();
        $this->getJson('/api/admin/kishoju/rooms')->assertForbidden();
    }

    public function test_admin_reaches_input_validation(): void
    {
        $this->actingAs((new User)->forceFill(['id'=>2,'is_admin'=>true]));
        $this->postJson('/api/crystal-rules', [])->assertUnprocessable();
    }
}
