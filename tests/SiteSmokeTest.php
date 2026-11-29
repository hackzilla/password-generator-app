<?php

declare(strict_types=1);

namespace App\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;

final class SiteSmokeTest extends WebTestCase
{
    public function testHomepageRedirectsToDefaultLocale(): void
    {
        $client = static::createClient();
        $client->request('GET', '/');

        self::assertResponseRedirects('/en/');
    }

    #[DataProvider('pages')]
    public function testLocalizedPagesRender(string $path, string $heading): void
    {
        $client = static::createClient();
        $client->request('GET', $path);

        self::assertResponseIsSuccessful();
        self::assertSelectorTextContains('h2', $heading);
    }

    /** @return iterable<string, array{string, string}> */
    public static function pages(): iterable
    {
        yield 'English computer' => ['/en/computer', 'Computer Password Generator'];
        yield 'French human' => ['/fr/human', 'Générateur'];
        yield 'Bulgarian hybrid' => ['/bg/hybrid', 'Hybrid Password Generator'];
        yield 'About' => ['/en/about', 'About'];
    }

    public function testComputerModeGeneratesRequestedPasswords(): void
    {
        $client = static::createClient();
        $crawler = $client->request('GET', '/en/computer?quantity=2&length=16&uppercase=1&lowercase=1&numbers=1');

        self::assertResponseIsSuccessful();
        $passwords = $crawler->filter('.passwords li');
        self::assertCount(2, $passwords);

        foreach ($passwords as $password) {
            self::assertSame(16, mb_strlen(trim($password->textContent)));
        }
    }

    public function testHumanModeGeneratesSixWordPassphrase(): void
    {
        $client = static::createClient();
        $crawler = $client->request('GET', '/en/human?quantity=1&words=6&min=5&max=10');

        self::assertResponseIsSuccessful();
        $passwords = $crawler->filter('.passwords li');
        self::assertCount(1, $passwords);
        self::assertCount(6, explode('-', trim($passwords->text())));
    }
}
