<?php

namespace Tests\Feature;

use App\Models\Family;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * The English | বাংলা switch on the public website.
 */
class SiteLanguageTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_site_is_english_by_default_and_shows_the_switch(): void
    {
        $this->get('/')
            ->assertOk()
            ->assertSee('<html lang="en">', false)
            ->assertSee('Never miss a dose')
            ->assertSee(route('site.language', 'bn'), false)
            ->assertSee('বাংলা');
    }

    public function test_switching_to_bangla_translates_every_public_page_and_is_remembered(): void
    {
        $this->from('/how-it-works')->get('/language/bn')->assertRedirect('/how-it-works');

        $this->get('/')->assertOk()
            ->assertSee('<html lang="bn">', false)
            ->assertSee('একটি ডোজও বাদ যাবে না')
            ->assertSee('০৮:০০')          // times in Bangla digits
            ->assertDontSee('One ordinary day');

        $this->get('/how-it-works')->assertOk()->assertSee('SmartMMS কীভাবে কাজ করে')->assertSee('দুটি বোতাম ১৫ সেকেন্ড চেপে রাখলে');
        $this->get('/why-smartmms')->assertOk()->assertSee('পরিবারের কেন SmartMMS দরকার');
        $this->get('/support')->assertOk()->assertSee('আসল মানুষ, সত্যিকারের সাহায্য');
        $this->get('/faq')->assertOk()->assertSee('প্রশ্ন ও উত্তর');
        $this->get('/request-account')->assertOk()->assertSee('অনুরোধ পাঠান');

        $this->get('/language/en');
        $this->get('/')->assertSee('Never miss a dose. Even when you are not at home.')->assertSee('08:00');
    }

    public function test_form_errors_follow_the_language(): void
    {
        $this->get('/language/bn');

        $this->from('/request-account')->post('/request-account', ['family_name' => 'Hossain Family'])
            ->assertRedirect('/request-account');

        $this->get('/request-account')
            ->assertSee('নিচের লাল লেখাগুলো দেখুন।')
            ->assertSee('একটি ফোন নম্বর লিখুন, যাতে আমরা ফোন করতে পারি।');
    }

    public function test_an_unknown_language_is_refused_and_outside_links_are_not_followed(): void
    {
        $this->get('/language/fr')->assertNotFound();

        $this->from('https://evil.example/page')->get('/language/bn')->assertRedirect(route('home'));
    }

    public function test_the_family_area_stays_english(): void
    {
        $family = Family::factory()->create();
        $owner = User::factory()->create([
            'role' => User::ROLE_FAMILY_OWNER,
            'family_id' => $family->id,
            'must_change_password' => false,
        ]);

        $this->get('/language/bn');

        $this->actingAs($owner)->get('/dashboard')->assertOk()->assertSee('<html lang="en">', false);
    }
}
